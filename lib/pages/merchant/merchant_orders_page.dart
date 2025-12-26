import 'package:flutter/material.dart';
import '../../services/api.dart';
import '../../theme.dart';

class MerchantOrdersPage extends StatefulWidget {
  const MerchantOrdersPage({super.key});

  @override
  State<MerchantOrdersPage> createState() => _MerchantOrdersPageState();
}

class _MerchantOrdersPageState extends State<MerchantOrdersPage> {
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getMerchantOrders();
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        setState(() => _orders = List<dynamic>.from(resp.data['data'] ?? []));
      } else {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '加载失败')),
          );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载失败: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(int orderId, String status) async {
    try {
      final resp = await ApiService.updateMerchantOrderStatus(orderId, status);
      if (resp.data['ok'] == true) {
        await _load();
      } else {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '更新失败')),
          );
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('更新失败: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      backgroundColor: AppTheme.background,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _orders.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 200),
                        Center(child: Text('暂无订单')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 100),
                      itemCount: _orders.length,
                      itemBuilder: (ctx, i) {
                        final o = _orders[i] as Map<String, dynamic>;
                        final order = o['Order'] ?? o['order'] ?? o;
                        return Card(
                          child: ListTile(
                            title: Text('订单 #${o['id'] ?? order['id'] ?? ''}'),
                            subtitle: Text(
                              '状态: ${o['status'] ?? order['status'] ?? ''} • 总价: ¥${order['total_price'] ?? ''}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (val) =>
                                  _updateStatus(o['id'] ?? order['id'], val),
                              itemBuilder: (ctx) => [
                                const PopupMenuItem(
                                  value: 'processing',
                                  child: Text('处理中'),
                                ),
                                const PopupMenuItem(
                                  value: 'finished',
                                  child: Text('已完成'),
                                ),
                                const PopupMenuItem(
                                  value: 'cancelled',
                                  child: Text('已取消'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
