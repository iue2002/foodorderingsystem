import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../providers/auth_provider.dart';
import '../../models/order_model.dart';

class OrdersListPage extends StatefulWidget {
  const OrdersListPage({super.key});

  @override
  State<OrdersListPage> createState() => _OrdersListPageState();
}

class _OrdersListPageState extends State<OrdersListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<OrderModel> _orders = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    if (!mounted) return;
    setState(() => _loading = true);
    _errorMessage = null;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _errorMessage = '请先登录';
          });
        }
        return;
      }

      final userId = authProvider.user!.id;
      final resp = await ApiService.getUserOrders(userId);

      if (resp.data['ok'] == true) {
        if (!mounted) return;
        List<OrderModel> orders = List<OrderModel>.from(
          (resp.data['data'] as List).map((d) => OrderModel.fromJson(d)),
        );
        setState(() {
          _orders = orders;
          _loading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _loading = false;
            _errorMessage = resp.data['error']?.toString() ?? '加载失败';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _errorMessage = '加载失败: $e';
        });
      }
    }
  }

  Future<void> _cancelOrder(int orderId) async {
    try {
      final resp = await ApiService.cancelOrder(orderId);
      if (resp.data['ok'] == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('订单已取消'),
            backgroundColor: AppTheme.successGreen,
          ),
        );
        _loadOrders();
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

  List<OrderModel> _getFilteredOrders(String status) {
    if (status == 'all') {
      return _orders;
    }
    return _orders.where((order) {
      switch (status) {
        case 'pending':
          return order.status == 'pending';
        case 'delivering':
          return order.status == 'delivering';
        case 'delivered':
          return order.status == 'delivered';
        case 'completed':
          return order.status == 'completed';
        case 'cancelled':
          return order.status == 'cancelled';
        default:
          return false;
      }
    }).toList();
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
            Tab(text: '待配送'),
            Tab(text: '配送中'),
            Tab(text: '已完成'),
            Tab(text: '已取消'),
          ],
          labelStyle: const TextStyle(
            fontSize: AppTheme.fontSizeCaption,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOrdersList('all'),
          _buildOrdersList('pending'),
          _buildOrdersList('delivering'),
          _buildOrdersList('delivered'),
          _buildOrdersList('completed'),
          _buildOrdersList('cancelled'),
        ],
      ),
    );
  }

  Widget _buildOrdersList(String status) {
    final filteredOrders = _getFilteredOrders(status);

    if (filteredOrders.isEmpty) {
      return _buildEmptyOrders();
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          return _buildOrderCard(filteredOrders[index]);
        },
      ),
    );
  }

  Widget _buildEmptyOrders() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: AppTheme.errorRed),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeLarge,
                color: AppTheme.errorRed,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _loadOrders, child: const Text('重试')),
          ],
        ),
      );
    }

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
            style: TextStyle(
              fontSize: AppTheme.fontSizeMedium,
              color: AppTheme.textDisabled,
            ),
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

  Widget _buildOrderCard(OrderModel order) {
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
                    child: const Icon(
                      Icons.store,
                      size: 12,
                      color: AppTheme.primaryOrange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.items.isNotEmpty
                          ? (order.items[0].dish?.shopName ?? '未知店铺')
                          : '未知店铺',
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeMedium,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _getOrderStatusText(order.status),
                    style: TextStyle(
                      fontSize: AppTheme.fontSizeSmall,
                      color: _getOrderStatusColor(order.status),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 订单商品
              Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ...List.generate(
                            order.items.length > 3 ? 3 : order.items.length,
                            (i) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppTheme.background,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusSmall,
                                  ),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child:
                                    order.items[i].dish != null &&
                                        order
                                            .items[i]
                                            .dish!
                                            .displayImage
                                            .isNotEmpty
                                    ? Image.network(
                                        order.items[i].dish!.displayImage,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        height: double.infinity,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.restaurant,
                                                size: 20,
                                                color: AppTheme.textSecondary,
                                              );
                                            },
                                      )
                                    : const Icon(
                                        Icons.restaurant,
                                        size: 20,
                                        color: AppTheme.textSecondary,
                                      ),
                              ),
                            ),
                          ),
                          if (order.items.length > 3) ...[
                            const SizedBox(width: 4),
                            Text(
                              '等${order.items.length}件商品',
                              style: const TextStyle(
                                fontSize: AppTheme.fontSizeSmall,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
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

              const SizedBox(height: 12),

              // 订单操作
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.createTime,
                      style: const TextStyle(
                        fontSize: AppTheme.fontSizeSmall,
                        color: AppTheme.textDisabled,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (order.status == 'pending') ...[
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
                                child: const Text('再想想'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(ctx, true);
                                  await _cancelOrder(order.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.errorRed,
                                ),
                                child: const Text('确认取消'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          _loadOrders();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.textSecondary),
                        minimumSize: const Size(70, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                        GoRouter.of(context).go('/user/payment/${order.id}');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryOrange,
                        minimumSize: const Size(70, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '去支付',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ] else if (order.status == 'completed') ...[
                    OutlinedButton(
                      onPressed: () {
                        // 再来一单
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.primaryOrange),
                        minimumSize: const Size(70, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                        minimumSize: const Size(70, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                      ),
                      child: const Text(
                        '去评价',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ] else if (order.status == 'cancelled') ...[
                    OutlinedButton(
                      onPressed: () {
                        // 删除订单
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppTheme.textSecondary),
                        minimumSize: const Size(70, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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

  Color _getOrderStatusColor(String status) {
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
        return AppTheme.textDisabled;
      default:
        return AppTheme.textSecondary;
    }
  }
}
