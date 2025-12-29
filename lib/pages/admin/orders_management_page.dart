import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../providers/admin_provider.dart';
import '../../models/order_model.dart';

class OrdersManagementPage extends StatefulWidget {
  const OrdersManagementPage({super.key});

  @override
  State<OrdersManagementPage> createState() => _OrdersManagementPageState();
}

class _OrdersManagementPageState extends State<OrdersManagementPage> {
  String _selectedStatus = 'all';
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final admin = Provider.of<AdminProvider>(context, listen: false);
    final status = _selectedStatus == 'all' ? null : _selectedStatus;
    await admin.loadOrders(refresh: true, status: status);
  }

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('订单管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          if (admin.isLoadingOrders)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            tooltip: '刷新',
          ),
        ],
      ),
      body: Column(
        children: [
          // 状态筛选
          _buildStatusFilter(admin),
          const Divider(height: 1),
          // 订单列表
          Expanded(
            child: admin.isLoadingOrders && admin.orders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : admin.orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 64, color: AppTheme.textDisabled),
                            const SizedBox(height: 16),
                            Text(
                              '暂无订单',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadOrders,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: admin.orders.length,
                          itemBuilder: (context, index) {
                            return _buildOrderCard(admin.orders[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(AdminProvider admin) {
    final statusList = [
      {'value': 'all', 'label': '全部'},
      {'value': 'pending', 'label': '待支付'},
      {'value': 'delivering', 'label': '待配送'},
      {'value': 'delivered', 'label': '配送中'},
      {'value': 'completed', 'label': '已完成'},
      {'value': 'cancelled', 'label': '已取消'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.surface,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: statusList.map((status) {
            final isSelected = _selectedStatus == status['value'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(status['label'] as String),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _selectedStatus = status['value'] as String);
                    _loadOrders();
                  }
                },
                selectedColor: AppTheme.primaryOrange.withOpacity(0.2),
                checkmarkColor: AppTheme.primaryOrange,
                labelStyle: TextStyle(
                  color: isSelected ? AppTheme.primaryOrange : AppTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                backgroundColor: AppTheme.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? AppTheme.primaryOrange : AppTheme.border,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showOrderDetail(order),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 订单头部
              Row(
                children: [
                  Text(
                    '订单 #${order.id}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _buildStatusChip(order.status),
                ],
              ),
              const SizedBox(height: 12),
              // 用户信息
              Row(
                children: [
                  Icon(Icons.person_outline, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    order.userName ?? '未知用户',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.store_outlined, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    '店铺ID: ${order.shopId ?? "-"}',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // 订单时间
              Text(
                '下单时间: ${_formatDateTime(order.createTime)}',
                style: TextStyle(
                  fontSize: AppTheme.fontSizeCaption,
                  color: AppTheme.textDisabled,
                ),
              ),
              const SizedBox(height: 8),
              // 菜品摘要
              _buildItemsSummary(order.items),
              const SizedBox(height: 12),
              // 价格和支付方式
              Row(
                children: [
                  Text(
                    '支付方式: ${_getPayTypeText(order.payType)}',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    order.formattedTotalPrice,
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeLarge,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ],
              ),
              if (order.cancelReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: AppTheme.errorRed),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '取消原因 (${order.cancelByText}): ${order.cancelReason}',
                          style: TextStyle(
                            fontSize: AppTheme.fontSizeSmall,
                            color: AppTheme.errorRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'pending':
        color = AppTheme.warningYellow;
        label = '待支付';
        break;
      case 'delivering':
        color = AppTheme.infoBlue;
        label = '待配送';
        break;
      case 'delivered':
        color = AppTheme.primaryOrange;
        label = '配送中';
        break;
      case 'completed':
        color = AppTheme.successGreen;
        label = '已完成';
        break;
      case 'cancelled':
        color = AppTheme.errorRed;
        label = '已取消';
        break;
      default:
        color = AppTheme.textDisabled;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppTheme.fontSizeSmall,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildItemsSummary(List<OrderDetailModel> items) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final displayItems = items.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...displayItems.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.dish?.name ?? '未知菜品'} x${item.quantity}',
                      style: TextStyle(
                        fontSize: AppTheme.fontSizeSmall,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    item.formattedPrice,
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            )),
        if (items.length > 3) ...[
          const SizedBox(height: 2),
          Text(
            '还有 ${items.length - 3} 个菜品',
            style: TextStyle(
              fontSize: AppTheme.fontSizeCaption,
              color: AppTheme.textDisabled,
            ),
          ),
        ],
      ],
    );
  }

  void _showOrderDetail(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radiusLarge)),
        ),
        child: SafeArea(
          child: DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder: (context, scrollController) => Column(
              children: [
                // 顶部指示器
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textDisabled,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // 标题栏
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Text(
                        '订单详情',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeXLarge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      _buildStatusChip(order.status),
                    ],
                  ),
                ),
                const Divider(height: 1),
                // 内容区域
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      // 订单基本信息
                      _buildDetailItem('订单号', '#${order.id}'),
                      _buildDetailItem('下单时间', _formatDateTime(order.createTime)),
                      _buildDetailItem('支付方式', _getPayTypeText(order.payType)),
                      if (order.payTime != null)
                        _buildDetailItem('支付时间', _formatDateTime(order.payTime!)),
                      if (order.userName != null)
                        _buildDetailItem('下单用户', order.userName!),
                      if (order.remark != null && order.remark!.isNotEmpty)
                        _buildDetailItem('备注', order.remark!),
                      const Divider(height: 24),
                      // 菜品列表
                      const Text(
                        '菜品清单',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeMedium,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...order.items.map((item) => _buildDetailItem(
                            item.dish?.name ?? '未知菜品',
                            'x${item.quantity} - ${item.formattedTotalPrice}',
                          )),
                      const Divider(height: 24),
                      // 总价
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '订单总额',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeLarge,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            order.formattedTotalPrice,
                            style: const TextStyle(
                              fontSize: AppTheme.fontSizeXXLarge,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // 操作按钮
                      if (order.status == 'pending' || order.status == 'delivering')
                        _buildActionButtons(order),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSmall,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSmall,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    final admin = Provider.of<AdminProvider>(context);

    List<String> availableStatuses;
    switch (order.status) {
      case 'pending':
        availableStatuses = ['delivering', 'cancelled'];
        break;
      case 'delivering':
        availableStatuses = ['completed', 'cancelled'];
        break;
      default:
        availableStatuses = [];
    }

    if (availableStatuses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: availableStatuses.map((status) {
        Color buttonColor;
        String label;
        switch (status) {
          case 'delivering':
            buttonColor = AppTheme.infoBlue;
            label = '开始配送';
            break;
          case 'completed':
            buttonColor = AppTheme.successGreen;
            label = '完成订单';
            break;
          case 'cancelled':
            buttonColor = AppTheme.errorRed;
            label = '取消订单';
            break;
          default:
            buttonColor = AppTheme.textDisabled;
            label = status;
        }

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('确认操作'),
                  content: Text('确定要将订单 #${order.id} 状态更改为 "$label" 吗？'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('取消'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('确定'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await admin.updateOrderStatus(order.id, status);
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
            ),
            child: Text(label),
          ),
        );
      }).toList(),
    );
  }

  String _formatDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  String _getPayTypeText(String payType) {
    switch (payType) {
      case 'wechat':
        return '微信支付';
      case 'alipay':
        return '支付宝';
      default:
        return payType;
    }
  }
}
