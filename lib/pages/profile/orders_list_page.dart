import 'package:flutter/material.dart';
import '../../theme.dart';

class OrdersListPage extends StatefulWidget {
  const OrdersListPage({super.key});

  @override
  State<OrdersListPage> createState() => _OrdersListPageState();
}

class _OrdersListPageState extends State<OrdersListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('我的订单'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppTheme.primaryOrange,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryOrange,
          indicatorSize: TabBarIndicatorSize.label,
          unselectedLabelStyle: const TextStyle(
            fontSize: AppTheme.fontSizeCaption,
            fontWeight: FontWeight.normal,
          ),
          tabs: const [
            Tab(text: '全部'),
            Tab(text: '待付款'),
            Tab(text: '待收货'),
            Tab(text: '已完成'),
            Tab(text: '已取消'),
          ],
          labelStyle: const TextStyle(fontSize: AppTheme.fontSizeCaption, fontWeight: FontWeight.w600),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersList('all'),
          _buildOrdersList('pending'),
          _buildOrdersList('paid'),
          _buildOrdersList('finished'),
          _buildOrdersList('cancelled'),
        ],
      ),
    );
  }

  Widget _buildOrdersList(String status) {
    // 模拟不同状态的订单数量
    final itemCount = status == 'all' ? 10 : 3;

    if (itemCount == 0) {
      return _buildEmptyOrders();
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return _buildOrderCard(index, status);
      },
    );
  }

  Widget _buildEmptyOrders() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 80,
            color: AppTheme.textDisabled,
          ),
          const SizedBox(height: 16),
          const Text(
            '暂无订单',
            style: TextStyle(
              fontSize: AppTheme.fontSizeXLarge,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '快去下单美食吧',
            style: TextStyle(fontSize: AppTheme.fontSizeMedium, color: AppTheme.textDisabled),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryOrange,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('去点餐'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(int index, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          // 跳转到订单详情
        },
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 订单头部
              Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      Icons.store,
                      size: 12,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '川味小厨',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _getOrderStatusText(status),
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: _getOrderStatusColor(status),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 订单商品
              Row(
                children: [
                  ...List.generate(
                    3,
                    (i) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Icon(
                          Icons.restaurant,
                          size: 20,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '等3件商品',
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '¥${(45 + index * 10).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeLarge,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 订单操作
              Row(
                children: [
                  Text(
                    '2025-12-${20 + index}',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: AppTheme.textDisabled,
                    ),
                  ),
                  const Spacer(),
                  if (status == 'pending') ...[
                    OutlinedButton(
                      onPressed: () {
                        // 取消订单
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.textSecondary),
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '取消订单',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        // 去支付
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '去支付',
                        style: TextStyle(fontSize: AppTheme.fontSizeSmall, color: Colors.white),
                      ),
                    ),
                  ] else if (status == 'finished') ...[
                    OutlinedButton(
                      onPressed: () {
                        // 再来一单
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryOrange),
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '再来一单',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        // 去评价
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '去评价',
                        style: TextStyle(fontSize: AppTheme.fontSizeSmall, color: Colors.white),
                      ),
                    ),
                  ] else if (status == 'cancelled') ...[
                    OutlinedButton(
                      onPressed: () {
                        // 删除订单
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.textSecondary),
                        minimumSize: const Size(80, 32),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '删除订单',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getOrderStatusText(String status) {
    switch (status) {
      case 'pending':
        return '待付款';
      case 'paid':
        return '待收货';
      case 'finished':
        return '已完成';
      case 'cancelled':
        return '已取消';
      default:
        return '全部';
    }
  }

  Color _getOrderStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningYellow;
      case 'paid':
        return AppTheme.infoBlue;
      case 'finished':
        return AppTheme.successGreen;
      case 'cancelled':
        return AppTheme.textDisabled;
      default:
        return AppTheme.textSecondary;
    }
  }
}
