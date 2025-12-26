import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/auth_service.dart';
import '../../services/api.dart';
import '../../providers/auth_provider.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final uid = await AuthService.getCurrentUserId();
    if (uid != null) {
      final resp = await ApiService.getUserDetail(uid);
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        setState(() => _user = Map<String, dynamic>.from(resp.data['data']));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _changePassword() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改密码'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: '请输入新密码',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
            ),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (ok == true && controller.text.isNotEmpty) {
      final uid = await AuthService.getCurrentUserId();
      if (uid != null) {
        final resp = await ApiService.changeUserPassword(uid, controller.text);
        if (resp.data['ok'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('密码已修改'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _updateAvatar() async {
    final controller = TextEditingController(
      text: _user?['avatar']?.toString() ?? '',
    );
    final ok = await showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改头像'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '请输入头像 URL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final uid = await AuthService.getCurrentUserId();
      if (uid != null) {
        final resp = await ApiService.updateUser(uid, {
          'avatar': controller.text,
        });
        if (resp.data['ok'] == true) {
          await _load();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('头像已更新'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: const Text('退出'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      if (mounted) {
        context.go('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // 用户信息头部
                SliverToBoxAdapter(
                  child: Container(
                    color: AppTheme.surface,
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 60,
                      bottom: 24,
                    ),
                    child: Column(
                      children: [
                        // 头像
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryOrange.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: _user != null &&
                                  (_user!['avatar'] ?? '') != ''
                              ? ClipOval(
                                  child: Image.network(
                                    _user!['avatar'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Icon(
                                        Icons.person,
                                        size: 40,
                                        color: AppTheme.primaryOrange,
                                      );
                                    },
                                  ),
                                )
                              : Icon(
                                  Icons.person,
                                  size: 40,
                                  color: AppTheme.primaryOrange,
                                ),
                        ),
                        const SizedBox(height: 12),
                        // 用户名
                        Text(
                          _user?['username'] ?? '管理员',
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeXXLarge,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // 邮箱/手机号
                        Text(
                          _user?['email'] ?? _user?['phone'] ?? '',
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeMedium,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 设置选项列表
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // 账号设置分组
                      _buildSettingItem(
                        icon: Icons.person_outline,
                        title: '个人资料',
                        subtitle: '查看和修改个人信息',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.image_outlined,
                        title: '头像设置',
                        subtitle: '更换您的头像',
                        onTap: _updateAvatar,
                      ),
                      _buildSettingItem(
                        icon: Icons.lock_outline,
                        title: '修改密码',
                        subtitle: '更改登录密码',
                        onTap: _changePassword,
                      ),
                      // 其他设置分组
                      _buildSettingItem(
                        icon: Icons.help_outline,
                        title: '帮助中心',
                        subtitle: '查看常见问题',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.info_outline,
                        title: '关于我们',
                        subtitle: '版本信息',
                        onTap: () {},
                      ),
                      // 退出登录
                      _buildLogoutButton(),

                      // 底部间距
                      const SizedBox(height: 24),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      child: Material(
        color: AppTheme.surface,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryOrange,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: AppTheme.fontSizeSmall,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.textDisabled,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _logout,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.errorRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.logout,
                  color: AppTheme.errorRed,
                  size: 22,
                ),
                SizedBox(width: 8),
                Text(
                  '退出登录',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeMedium,
                    color: AppTheme.errorRed,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
