import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final resp = await ApiService.getMerchantOrders(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );
      if (resp.data['ok'] == true) {
        if (!mounted) return;
        setState(() => _orders = List<dynamic>.from(resp.data['data'] ?? []));
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['error']?.toString() ?? '加载失败')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('加载失败: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'pending':
        return '待支付';
      case 'delivering':
        return '待配送';
      case 'delivered':
        return '配送中';
      case 'completed':
        return '已完成';
      case 'cancelled':
        return '已取消';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningYellow;
      case 'delivering':
        return AppTheme.infoBlue;
      case 'delivered':
        return AppTheme.primaryOrange;
      case 'completed':
        return AppTheme.successGreen;
      case 'cancelled':
        return AppTheme.textSecondary;
      default:
        return AppTheme.textSecondary;
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFFFF3E0);
      case 'delivering':
        return const Color(0xFFE3F2FD);
      case 'delivered':
        return const Color(0xFFFFE0B2);
      case 'completed':
        return const Color(0xFFE8F5E9);
      case 'cancelled':
        return const Color(0xFFF5F5F5);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Future<void> _cancelOrder(int orderId) async {
    try {
      final resp = await ApiService.cancelOrder(orderId, cancelBy: 'merchant');
      if (resp.data['ok'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('订单已取消'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        _load();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.data['error']?.toString() ?? '取消失败'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('取消失败: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _completeDelivery(int orderId) async {
    try {
      // 商家点击完成配送，订单直接完成
      final resp = await ApiService.completeOrder(orderId);
      if (resp.data['ok'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('订单已完成'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        _load();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(resp.data['error']?.toString() ?? '操作失败'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('操作失败: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 状态筛选栏
                Container(
                  color: AppTheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildStatusChip('all', '全部'),
                        _buildStatusChip('pending', '待支付'),
                        _buildStatusChip('delivering', '待配送'),
                        _buildStatusChip('delivered', '配送中'),
                        _buildStatusChip('completed', '已完成'),
                        _buildStatusChip('cancelled', '已取消'),
                      ],
                    ),
                  ),
                ),
                // 订单列表
                Expanded(
                  child: _orders.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 64,
                                color: AppTheme.textSecondary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '暂无订单',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: AppTheme.fontSizeMedium,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: _orders.length,
                            itemBuilder: (ctx, i) => _buildOrderCard(
                              _orders[i] as Map<String, dynamic>,
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderId = order['id'] ?? 0;
    final status = order['status'] ?? '';
    final totalPrice = double.tryParse('${order['total_price']}') ?? 0;
    final createTime = order['create_time'];
    final items = order['items'] as List<dynamic>? ?? [];
    final user = order['user'] as Map<String, dynamic>?;
    final address = order['address'] as Map<String, dynamic>?;

    // 格式化时间
    String formattedTime = '';
    if (createTime != null) {
      try {
        final dateTime = DateTime.parse(createTime);
        formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
      } catch (e) {
        formattedTime = '';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 订单头部
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppTheme.radiusMedium),
                topRight: Radius.circular(AppTheme.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                // 订单号
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '订单 #$orderId',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (formattedTime.isNotEmpty)
                        Text(
                          formattedTime,
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeCaption,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                // 状态标签
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusBgColor(status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(status),
                    style: TextStyle(
                      color: _getStatusColor(status),
                      fontSize: AppTheme.fontSizeSmall,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 用户信息
          if (user != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.person, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      user['username'] ?? '未知用户',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSmall,
                        color: AppTheme.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (user['phone'] != null) ...[
                    const SizedBox(width: 12),
                    Icon(Icons.phone, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        user['phone'],
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          // 收货地址
          if (address != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppTheme.border, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (address['consignee'] != null)
                          Text(
                            '${address['consignee']} ${address['phone'] ?? ''}',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeSmall,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        if (address['detail'] != null)
                          Text(
                            address['detail'],
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeCaption,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          // 菜品列表
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '菜品详情',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeSmall,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ...items.map(
                  (item) => _buildOrderItem(item as Map<String, dynamic>),
                ),
              ],
            ),
          ),
          // 订单底部
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surface.withOpacity(0.5),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(AppTheme.radiusMedium),
                bottomRight: Radius.circular(AppTheme.radiusMedium),
              ),
            ),
            child: Row(
              children: [
                const Spacer(),
                Text(
                  '合计：',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeMedium,
                    color: AppTheme.textSecondary,
                  ),
                ),
                Text(
                  '¥${totalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeXLarge,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                // 操作按钮
                _buildActionButtons(orderId, status),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Map<String, dynamic> item) {
    final dish = item['dish'] as Map<String, dynamic>? ?? {};
    final dishName = dish['name'] ?? '未知菜品';
    final dishImage = dish['image'];
    final quantity = item['quantity'] ?? 0;
    final price = double.tryParse('${item['price']}') ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // 菜品图片
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppTheme.border,
              borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            ),
            child: dishImage != null && dishImage.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                    child: Image.network(
                      dishImage.startsWith('http')
                          ? dishImage
                          : 'http://localhost:3000$dishImage',
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => const Icon(
                        Icons.restaurant,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  )
                : const Icon(Icons.restaurant, color: AppTheme.textSecondary),
          ),
          const SizedBox(width: 12),
          // 菜品信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dishName,
                  style: TextStyle(
                    fontSize: AppTheme.fontSizeSmall,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '¥${price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeCaption,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'x$quantity',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSmall,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(int orderId, String status) {
    if (status == 'pending' || status == 'delivering') {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 取消按钮
          OutlinedButton(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('取消订单'),
                  content: const Text('确定要取消此订单吗？'),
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
                      child: const Text('确认取消'),
                    ),
                  ],
                ),
              );
              if (confirmed == true) {
                _cancelOrder(orderId);
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.errorRed,
              side: BorderSide(color: AppTheme.errorRed),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('取消订单'),
          ),
          const SizedBox(width: 8),
          // 配送按钮
          ElevatedButton(
            onPressed: status == 'pending'
                ? null
                : () => _completeDelivery(orderId),
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'delivering'
                  ? AppTheme.successGreen
                  : AppTheme.textSecondary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              elevation: 0,
            ),
            child: Text(status == 'delivering' ? '完成配送' : '待支付'),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildStatusChip(String value, String label) {
    final isSelected = _selectedStatus == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => _selectedStatus = selected ? value : 'all');
          _load();
        },
        selectedColor: AppTheme.primaryOrange,
        backgroundColor: AppTheme.surface,
        checkmarkColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppTheme.textPrimary,
          fontSize: AppTheme.fontSizeSmall,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryOrange : AppTheme.border,
          ),
        ),
      ),
    );
  }
}
