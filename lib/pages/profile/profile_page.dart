import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/api.dart';
import '../../widgets/adaptive_image.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  bool isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getCurrentUser();
      debugPrint('load user response: ${resp.data}');
      if (resp.data['ok'] == true) {
        if (mounted) {
          setState(() {
            _user = Map<String, dynamic>.from(resp.data['data']);
          });
          debugPrint('loaded user: $_user');
        }
      }
    } catch (e) {
      debugPrint('加载用户信息失败: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateAvatar() async {
    setState(() => isUploadingAvatar = true);
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        // 读取文件并转换为 base64
        final bytes = await image!.readAsBytes();
        final base64String = base64Encode(bytes);
        final mimeType = image.path.endsWith('.png')
            ? 'image/png'
            : (image.path.endsWith('.jpg') || image.path.endsWith('.jpeg'))
                ? 'image/jpeg'
                : 'image/jpeg';

        final avatarData = 'data:$mimeType;base64,$base64String';

        await ApiService.updateCurrentUser({
          'avatar': avatarData,
        });
        await _load();
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.updateAvatar(_user?['avatar'] ?? '');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('头像已更新'),
              backgroundColor: AppTheme.successGreen,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('upload avatar error: $e');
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

  Future<void> _editPhone() async {
    if (_user == null) return;

    final phoneCtrl = TextEditingController(text: _user!['phone'] ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改手机号'),
        content: TextField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: '手机号',
            prefixIcon: Icon(Icons.phone),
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

    if (result == true) {
      try {
        final resp = await ApiService.updateCurrentUser({
          'phone': phoneCtrl.text.trim(),
        });
        if (resp.data['ok'] == true) {
          await _load();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('手机号已修改'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(resp.data['message']?.toString() ?? resp.data['error']?.toString() ?? '修改失败')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('修改失败: $e')),
          );
        }
      }
    }
    phoneCtrl.dispose();
  }

  Future<void> _editEmail() async {
    if (_user == null) return;

    final emailCtrl = TextEditingController(text: _user!['email'] ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改邮箱'),
        content: TextField(
          controller: emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: '邮箱',
            prefixIcon: Icon(Icons.email),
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

    if (result == true) {
      try {
        final resp = await ApiService.updateCurrentUser({
          'email': emailCtrl.text.trim(),
        });
        if (resp.data['ok'] == true) {
          await _load();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('邮箱已修改'),
                backgroundColor: AppTheme.successGreen,
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(resp.data['message']?.toString() ?? resp.data['error']?.toString() ?? '修改失败')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('修改失败: $e')),
          );
        }
      }
    }
    emailCtrl.dispose();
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
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.logout();
        if (mounted) {
          context.go('/login');
        }
      } catch (e) {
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
                                          child: AdaptiveImage(
                                            url: _user!['avatar'],
                                            width: 80,
                                            height: 80,
                                            borderRadius: 40,
                                            fit: BoxFit.cover,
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
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(Colors.white),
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
                          _user?['username'] ?? '用户',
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
                      // 菜单选项
                      _buildMenuItem(
                        icon: Icons.phone_outlined,
                        title: '修改手机号',
                        subtitle: _user != null ? '手机号: ${_user!['phone'] ?? '未设置'}' : '手机号: 未设置',
                        onTap: _editPhone,
                      ),
                      _buildMenuItem(
                        icon: Icons.email_outlined,
                        title: '修改邮箱',
                        subtitle: _user != null ? '邮箱: ${_user!['email'] ?? '未设置'}' : '邮箱: 未设置',
                        onTap: _editEmail,
                      ),
                      _buildMenuItem(
                        icon: Icons.receipt_long,
                        title: '我的订单',
                        subtitle: '查看订单历史',
                        onTap: () {
                          context.go('/user/profile/orders');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.favorite,
                        title: '我的收藏',
                        subtitle: '收藏的菜品',
                        onTap: () {},
                      ),
                      _buildMenuItem(
                        icon: Icons.location_on,
                        title: '收货地址',
                        subtitle: '管理收货地址',
                        onTap: () {
                          context.go('/user/profile/addresses');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.local_offer,
                        title: '优惠券',
                        subtitle: '我的优惠券',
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

  Widget _buildMenuItem({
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
                          subtitle!,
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
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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
