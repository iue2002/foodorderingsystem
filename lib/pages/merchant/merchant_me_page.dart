import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/adaptive_image.dart';
import 'dart:io';
import 'dart:convert';

class MerchantMePage extends StatefulWidget {
  const MerchantMePage({super.key});

  @override
  State<MerchantMePage> createState() => _MerchantMePageState();
}

class _MerchantMePageState extends State<MerchantMePage> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  String? _avatarPreview;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getMerchantMe();
      if (resp.data['ok'] == true) {
        setState(() {
          _user = Map<String, dynamic>.from(resp.data['data']);
          _avatarPreview = _user!['avatar'];
        });
      }
    } catch (e) {
      debugPrint('加载用户数据失败: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final base64Str = base64Encode(bytes);
      final mime = file.mimeType ?? 'image/png';
      final dataUri = 'data:$mime;base64,$base64Str';

      setState(() => _avatarPreview = dataUri);

      final resp = await ApiService.updateMerchantMe({'avatar': dataUri});
      if (resp.data['ok'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('头像更新成功'), backgroundColor: AppTheme.successGreen),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['message'] ?? '头像更新失败')),
          );
        }
      }
    } catch (e) {
      debugPrint('头像更新失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('头像更新失败: $e')),
        );
      }
    }
  }

  Future<void> _editPhone() async {
    if (_user == null) return;

    final phoneCtrl = TextEditingController(text: _user!['phone'] ?? '');

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('修改手机号'),
          content: TextField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: '手机号'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('确定'),
            ),
          ],
        ),
      );

      if (result != true) return;

      final resp = await ApiService.updateMerchantMe({
        'phone': phoneCtrl.text.trim(),
      });
      if (resp.data['ok'] == true) {
        await _loadUserData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('手机号修改成功'), backgroundColor: AppTheme.successGreen),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['message'] ?? '修改失败')),
          );
        }
      }
    } catch (e) {
      debugPrint('修改手机号失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改手机号失败: $e')),
        );
      }
    } finally {
      phoneCtrl.dispose();
    }
  }

  Future<void> _editEmail() async {
    if (_user == null) return;

    final emailCtrl = TextEditingController(text: _user!['email'] ?? '');

    try {
      final result = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('修改邮箱'),
          content: TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: '邮箱'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('确定'),
            ),
          ],
        ),
      );

      if (result != true) return;

      final resp = await ApiService.updateMerchantMe({
        'email': emailCtrl.text.trim(),
      });
      if (resp.data['ok'] == true) {
        await _loadUserData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('邮箱修改成功'), backgroundColor: AppTheme.successGreen),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['message'] ?? '修改失败')),
          );
        }
      }
    } catch (e) {
      debugPrint('修改邮箱失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改邮箱失败: $e')),
        );
      }
    } finally {
      emailCtrl.dispose();
    }
  }

  Future<void> _changePassword() async {
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改密码'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '旧密码'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '新密码'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: '确认新密码'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              if (newPassCtrl.text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('新密码不能为空')),
                );
                return;
              }
              if (newPassCtrl.text != confirmPassCtrl.text) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('两次输入的密码不一致')),
                );
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (result != true) {
      oldPassCtrl.dispose();
      newPassCtrl.dispose();
      confirmPassCtrl.dispose();
      return;
    }

    try {
      final resp = await ApiService.changeMerchantPassword(
        oldPassCtrl.text.trim(),
        newPassCtrl.text.trim(),
      );
      if (resp.data['ok'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('密码修改成功'), backgroundColor: AppTheme.successGreen),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['message'] ?? '修改失败')),
          );
        }
      }
    } catch (e) {
      debugPrint('修改密码失败: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改密码失败: $e')),
        );
      }
    } finally {
      oldPassCtrl.dispose();
      newPassCtrl.dispose();
      confirmPassCtrl.dispose();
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
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('确定'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // 使用 AuthProvider 的 logout 方法，会清除用户状态并通知监听器
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.logout();
        if (mounted) {
          context.go('/login');
        }
      } catch (e) {
        debugPrint('退出登录失败: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('退出登录失败: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('我的'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 用户头像区域
                  Center(
                    child: GestureDetector(
                      onTap: _pickAndUploadAvatar,
                      child: Stack(
                        children: [
                          AdaptiveImage(
                            url: _avatarPreview,
                            width: 80,
                            height: 80,
                            borderRadius: 40,
                            fit: BoxFit.cover,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryOrange,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _user != null ? (_user!['username'] ?? '') : '',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeXLarge,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 菜单列表
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.phone, color: AppTheme.primaryOrange, size: 18),
                          ),
                          title: const Text('修改手机号'),
                          subtitle: _user != null
                              ? Text('手机号: ${_user!['phone'] ?? '未设置'}')
                              : const Text('手机号: 未设置'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _editPhone,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.email, color: AppTheme.primaryOrange, size: 18),
                          ),
                          title: const Text('修改邮箱'),
                          subtitle: _user != null
                              ? Text('邮箱: ${_user!['email'] ?? '未设置'}')
                              : const Text('邮箱: 未设置'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _editEmail,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.lock_reset, color: AppTheme.primaryOrange, size: 18),
                          ),
                          title: const Text('修改密码'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _changePassword,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.store, color: AppTheme.primaryOrange, size: 18),
                          ),
                          title: const Text('店铺设置'),
                          subtitle: _user != null
                              ? Text('店铺: ${_user!['username'] ?? '未设置'}')
                              : const Text('店铺: 未设置'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            context.go('/merchant/shop');
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.errorRed.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.logout, color: AppTheme.errorRed, size: 18),
                          ),
                          title: const Text('退出登录', style: TextStyle(color: AppTheme.errorRed)),
                          onTap: _logout,
                        ),
                      ],
                    ),
                  ),

                  // 底部间距，防止底部导航栏遮挡内容
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}
