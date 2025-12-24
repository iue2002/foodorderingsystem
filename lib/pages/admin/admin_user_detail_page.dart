import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../theme.dart';

class AdminUserDetailPage extends StatefulWidget {
  final int userId;
  const AdminUserDetailPage({super.key, required this.userId});

  @override
  State<AdminUserDetailPage> createState() => _AdminUserDetailPageState();
}

class _AdminUserDetailPageState extends State<AdminUserDetailPage> {
  Map<String, dynamic>? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getUserDetail(widget.userId);
      if (resp.data['ok'] == true) {
        setState(() => _user = Map<String, dynamic>.from(resp.data['data']));
      }
    } catch (e) {
      // ignore
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteUser() async {
    final ok = await ApiService.deleteUser(widget.userId);
    if (ok.data['ok'] == true) {
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _changePassword() async {
    final controller = TextEditingController();
    final res = await showDialog<bool?>(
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
    if (res == true && controller.text.isNotEmpty) {
      final resp = await ApiService.changeUserPassword(
        widget.userId,
        controller.text,
      );
      if (resp.data['ok'] == true) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('已修改密码')));
      }
    }
  }

  Future<void> _refundOrder() async {
    final orderController = TextEditingController();
    final ok = await showDialog<bool?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退款订单ID'),
        content: TextField(controller: orderController),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('退款'),
          ),
        ],
      ),
    );
    if (ok == true && orderController.text.isNotEmpty) {
      final orderId = int.tryParse(orderController.text);
      if (orderId != null) {
        final resp = await ApiService.refundOrder(widget.userId, orderId);
        if (resp.data['ok'] == true) {
          if (mounted)
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('退款已处理')));
        }
      }
    }
  }

  Future<void> _updateAvatar() async {
    final controller = TextEditingController(
      text: _user?['avatar']?.toString() ?? '',
    );
    final res = await showDialog<bool?>(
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
    if (res == true) {
      final resp = await ApiService.updateUser(widget.userId, {
        'avatar': controller.text,
      });
      if (resp.data['ok'] == true) {
        await _load();
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('已更新头像')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('用户详情'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
      ),
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _user == null
          ? const Center(child: Text('未找到用户'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundImage:
                            _user!['avatar'] != null && _user!['avatar'] != ''
                            ? NetworkImage(_user!['avatar']) as ImageProvider
                            : null,
                        child:
                            _user!['avatar'] == null || _user!['avatar'] == ''
                            ? const Icon(Icons.person, size: 36)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(_user!['username'] ?? ''),
                      const SizedBox(height: 8),
                      Text(_user!['email'] ?? ''),
                      const SizedBox(height: 8),
                      Text('角色：${_user!['role'] ?? ''}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _updateAvatar,
                  child: const Text('修改头像'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _changePassword,
                  child: const Text('修改密码'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _refundOrder,
                  child: const Text('退款（按订单ID）'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _deleteUser,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('删除用户'),
                ),
              ],
            ),
    );
  }
}
