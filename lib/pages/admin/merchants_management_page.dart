import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../theme.dart';

class MerchantsManagementPage extends StatelessWidget {
  const MerchantsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);
    final merchants = admin.getUsersByRole('merchant');
    return Scaffold(
      appBar: AppBar(
        title: const Text('商家管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: merchants.isEmpty
          ? Center(
              child: Text(
                '暂无商家',
                style: TextStyle(color: AppTheme.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: merchants.length,
              separatorBuilder: (_, __) => Divider(color: AppTheme.border),
              itemBuilder: (context, index) {
                final u = merchants[index];
                String statusText = '未知';
                if (u.status != null) {
                  switch (u.status) {
                    case 1:
                      statusText = '正常';
                      break;
                    case 0:
                      statusText = '禁用';
                      break;
                    case 2:
                      statusText = '待审核';
                      break;
                    default:
                      statusText = '未知';
                  }
                }

                return ListTile(
                  leading: CircleAvatar(
                    child: Text(u.username.isNotEmpty ? u.username.substring(0, 1).toUpperCase() : 'M'),
                  ),
                  title: Text(u.shopName ?? u.username),
                  subtitle: Text('${u.email ?? u.phone ?? ''} · $statusText'),
                  trailing: Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                );
              },
            ),
    );
  }
}
