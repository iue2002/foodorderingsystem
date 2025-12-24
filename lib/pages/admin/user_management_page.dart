import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../theme.dart';
import 'admin_user_detail_page.dart';

class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('用户管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: admin.isLoading && admin.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: admin.users.length,
              separatorBuilder: (_, __) => Divider(color: AppTheme.border),
              itemBuilder: (context, index) {
                final u = admin.users[index];
                String roleText = '用户';
                switch (u.role) {
                  case 'admin':
                    roleText = '管理员';
                    break;
                  case 'merchant':
                    roleText = '商家';
                    break;
                  case 'courier':
                    roleText = '配送员';
                    break;
                  default:
                    roleText = '用户';
                }

                return ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      u.username.isNotEmpty
                          ? u.username.substring(0, 1).toUpperCase()
                          : 'U',
                    ),
                  ),
                  title: Text(u.username),
                  subtitle: Text(u.email ?? u.phone ?? ''),
                  trailing: Text(roleText),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdminUserDetailPage(userId: u.id),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
