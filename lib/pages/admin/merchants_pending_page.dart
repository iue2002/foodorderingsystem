import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../theme.dart';

class MerchantsPendingPage extends StatefulWidget {
  const MerchantsPendingPage({super.key});

  @override
  State<MerchantsPendingPage> createState() => _MerchantsPendingPageState();
}

class _MerchantsPendingPageState extends State<MerchantsPendingPage> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final admin = Provider.of<AdminProvider>(context, listen: false);
      if (!mounted) return;
      setState(() => _loading = true);
      await admin.loadPendingMerchants();
      if (!mounted) return;
      setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('待审核商家申请'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : admin.pendingMerchants.isEmpty
          ? Center(
              child: Text(
                '暂无待审核的商家申请',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: admin.pendingMerchants.length,
              separatorBuilder: (_, __) => Divider(color: AppTheme.border),
              itemBuilder: (context, index) {
                final u = admin.pendingMerchants[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryOrange.withOpacity(0.1),
                    child: Icon(Icons.store, color: AppTheme.primaryOrange),
                  ),
                  title: Text(
                    u.username,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(u.email ?? u.phone ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final ok = await admin.approvePendingMerchant(u.id);
                          if (!mounted) return;
                          if (ok) setState(() {});
                        },
                        child: const Text('通过'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () async {
                          final ok = await admin.rejectPendingMerchant(u.id);
                          if (!mounted) return;
                          if (ok) setState(() {});
                        },
                        child: const Text(
                          '拒绝',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
