import 'package:flutter/material.dart';
import '../../theme.dart';
import '../../services/auth_service.dart';
import '../../services/api.dart';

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
        content: TextField(controller: controller, obscureText: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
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
          if (mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('密码已修改')));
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
        title: const Text('头像 URL'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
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
          if (mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('头像已更新')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统设置'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage:
                            _user != null && (_user!['avatar'] ?? '') != ''
                            ? NetworkImage(_user!['avatar']) as ImageProvider
                            : null,
                        child: _user == null || (_user!['avatar'] ?? '') == ''
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(_user?['username'] ?? ''),
                      const SizedBox(height: 8),
                      Text(_user?['email'] ?? ''),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _updateAvatar,
                  child: const Text('修改头像'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _changePassword,
                  child: const Text('修改密码'),
                ),
              ],
            ),
    );
  }
}
