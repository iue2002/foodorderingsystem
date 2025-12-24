import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../widgets/adaptive_image.dart';

class MerchantHomePage extends StatefulWidget {
  const MerchantHomePage({super.key});

  @override
  State<MerchantHomePage> createState() => _MerchantHomePageState();
}

class _MerchantHomePageState extends State<MerchantHomePage> {
  Map<String, dynamic>? _shop;
  int _todayOrders = 0;
  double _todayRevenue = 0.0;
  int _pendingOrders = 0;
  double _completionRate = 0.0;
  bool _loadingStats = true;
  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('商家管理'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // 设置页面
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 商家信息卡片
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _shop != null &&
                            (_shop!['image'] ?? '').toString().isNotEmpty
                        ? AdaptiveImage(
                            url: _shop!['image'],
                            width: 60,
                            height: 60,
                            borderRadius: 12,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryOrange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.store,
                              size: 30,
                              color: AppTheme.primaryOrange,
                            ),
                          ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _shop != null ? (_shop!['name'] ?? '我的店铺') : '我的店铺',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeXLarge,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _shop != null
                                ? '营业状态：${(_shop!['status'] ?? 'pending')}'
                                : '加载中...',
                            style: TextStyle(
                              fontSize: AppTheme.fontSizeMedium,
                              color:
                                  _shop != null && _shop!['status'] == 'active'
                                  ? AppTheme.successGreen
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 统计数据
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    '今日订单',
                    _loadingStats ? '...' : '$_todayOrders',
                    Icons.receipt_long,
                    AppTheme.primaryOrange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    '今日收入',
                    _loadingStats
                        ? '...'
                        : '¥${_todayRevenue.toStringAsFixed(2)}',
                    Icons.attach_money,
                    AppTheme.successGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    '待处理',
                    _loadingStats ? '...' : '$_pendingOrders',
                    Icons.pending,
                    AppTheme.warningYellow,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    '完成率',
                    _loadingStats
                        ? '...'
                        : '${(_completionRate * 100).toStringAsFixed(0)}%',
                    Icons.trending_up,
                    AppTheme.infoBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // 快捷操作
            Text(
              '快捷操作',
              style: TextStyle(
                fontSize: AppTheme.fontSizeXLarge,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              // reduce aspect ratio to give more vertical room and avoid overflow on narrow screens
              childAspectRatio: 1.0,
              children: [
                _buildActionCard(
                  '菜品管理',
                  Icons.restaurant_menu,
                  AppTheme.primaryOrange,
                  () {
                    // 跳转到菜品管理
                    context.go('/merchant/dishes');
                  },
                ),
                _buildActionCard(
                  '订单管理',
                  Icons.list_alt,
                  AppTheme.successGreen,
                  () {
                    // 跳转到订单管理
                    context.go('/merchant/orders');
                  },
                ),
                _buildActionCard(
                  '营业数据',
                  Icons.analytics,
                  AppTheme.infoBlue,
                  () {
                    // 跳转到数据统计
                  },
                ),
                _buildActionCard(
                  '店铺设置',
                  Icons.settings,
                  AppTheme.textSecondary,
                  () {
                    // 跳转到店铺设置
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: AppTheme.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: AppTheme.fontSizeSmall,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          // slightly reduce padding to fit cramped grid cells better
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppTheme.fontSizeMedium,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _loadStats() async {
    setState(() {
      _loadingStats = true;
    });
    try {
      final shopResp = await ApiService.getMerchantShop();
      if (shopResp != null) {
        final body = shopResp.data;
        if (body is Map && body['ok'] == true) {
          final d = body['data'];
          if (d is Map) _shop = Map<String, dynamic>.from(d);
        }
      }

      final ordersResp = await ApiService.getMerchantOrders();
      if (ordersResp != null) {
        final body = ordersResp.data;
        List rows = [];
        if (body is Map)
          rows = body['data'] ?? [];
        else if (body is List)
          rows = body;
        final now = DateTime.now();
        int todayCount = 0;
        double todayRevenue = 0.0;
        int pending = 0;
        int completed = 0;
        for (final item in rows) {
          try {
            if (item == null) continue;
            final o = item is Map ? Map<String, dynamic>.from(item) : {};
            // create_time may exist on order_shop record
            final createdStr =
                (o['create_time'] ?? o['created_at'] ?? o['createdAt'] ?? '')
                    .toString();
            DateTime? created;
            if (createdStr.isNotEmpty) created = DateTime.tryParse(createdStr);

            // status might be on order_shop or inside order
            String status = '';
            if (o['status'] != null) status = o['status'].toString();
            if ((status == '' || status == null) && o['order'] is Map) {
              status = (o['order']['status'] ?? '').toString();
            }

            // amount may be inside order
            String amtStr = '0';
            if (o['order'] is Map) {
              amtStr = (o['order']['total_amount'] ?? o['order']['amount'] ?? 0)
                  .toString();
            } else {
              amtStr = (o['total_amount'] ?? o['amount'] ?? 0).toString();
            }

            if (created != null &&
                created.year == now.year &&
                created.month == now.month &&
                created.day == now.day) {
              todayCount += 1;
              todayRevenue += double.tryParse(amtStr) ?? 0.0;
            }
            if (status == 'pending' || status == 'new') pending += 1;
            if (status == 'finished' ||
                status == 'completed' ||
                status == 'done')
              completed += 1;
          } catch (_) {}
        }

        setState(() {
          _todayOrders = todayCount;
          _todayRevenue = todayRevenue;
          _pendingOrders = pending;
          _completionRate = (todayCount > 0) ? (completed / todayCount) : 0.0;
        });
      }
    } catch (e) {
      // ignore errors for now
    } finally {
      setState(() {
        _loadingStats = false;
      });
    }
  }
}
