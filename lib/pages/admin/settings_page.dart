import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/auth_service.dart';
import '../../services/api.dart';
import '../../services/upload_service.dart';
import '../../providers/auth_provider.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  bool isUploadingAvatar = false;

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

  Future<void> _changePhone() async {
    final controller = TextEditingController(
      text: _user?['phone']?.toString() ?? '',
    );
    final ok = await showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改手机号'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            hintText: '请输入手机号',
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
        final resp = await ApiService.updateUser(uid, {
          'phone': controller.text,
        });
        if (resp.data['ok'] == true) {
          await _load();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('手机号已修改'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _changeEmail() async {
    final controller = TextEditingController(
      text: _user?['email']?.toString() ?? '',
    );
    final ok = await showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改邮箱'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: '请输入邮箱地址',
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
        final resp = await ApiService.updateUser(uid, {
          'email': controller.text,
        });
        if (resp.data['ok'] == true) {
          await _load();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('邮箱已修改'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _updateAvatar() async {
    setState(() => isUploadingAvatar = true);
    try {
      final url = await UploadService.pickAndUploadImage(
        type: 'avatars',
      );
      if (url != null) {
        final uid = await AuthService.getCurrentUserId();
        if (uid != null) {
          final resp = await ApiService.updateUser(uid, {
            'avatar': url,
          });
          if (resp.data['ok'] == true) {
            // 更新Provider中的用户信息
            if (mounted) {
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              await authProvider.updateAvatar(url);
            }
            await _load();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('头像已更新'),
                  backgroundColor: AppTheme.successGreen,
                ),
              );
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('上传失败: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isUploadingAvatar = false);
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
                        // 头像（可点击修改）
                        GestureDetector(
                          onTap: isUploadingAvatar ? null : _updateAvatar,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.primaryOrange,
                                width: 2,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Center(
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
                                // 上传中加载
                                if (isUploadingAvatar)
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                  ),
                                // 编辑图标
                                if (!isUploadingAvatar)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryOrange,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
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
                        icon: Icons.phone_outlined,
                        title: '修改手机号',
                        subtitle: '更换手机号码',
                        onTap: _changePhone,
                      ),
                      _buildSettingItem(
                        icon: Icons.email_outlined,
                        title: '修改邮箱',
                        subtitle: '更换邮箱地址',
                        onTap: _changeEmail,
                      ),
                      _buildSettingItem(
                        icon: Icons.lock_outline,
                        title: '修改密码',
                        subtitle: '更改登录密码',
                        onTap: _changePassword,
                      ),
                      // 其他设置分组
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
