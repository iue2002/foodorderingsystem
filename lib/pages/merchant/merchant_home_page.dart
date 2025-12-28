import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme.dart';
import '../../services/api.dart';
import '../../widgets/adaptive_image.dart';
import 'merchant_profile_page.dart';
import 'merchant_settings_page.dart';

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
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MerchantSettingsPage(),
                ),
              );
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
                    if (_shop != null && (_shop!['image'] ?? '').toString().isNotEmpty)
                      AdaptiveImage(
                        url: _shop!['image'],
                        width: 60,
                        height: 60,
                        borderRadius: 12,
                        fit: BoxFit.cover,
                      )
                    else
                      Container(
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
                          Row(
                            children: [
                              Text(
                                '营业状态：',
                                style: TextStyle(
                                  fontSize: AppTheme.fontSizeMedium,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                              if (_shop != null)
                                Text(
                                  _shop!['status'] == 'active' ? '营业中' : '已打烊',
                                  style: TextStyle(
                                    fontSize: AppTheme.fontSizeMedium,
                                    color: _shop!['status'] == 'active'
                                        ? AppTheme.successGreen
                                        : AppTheme.errorRed,
                                  ),
                                ),
                              const Spacer(),
                              if (_shop != null)
                                Transform.scale(
                                  scale: 0.85,
                                  child: Switch(
                                    value: _shop!['status'] == 'active',
                                    onChanged: (value) {
                                      _toggleShopStatus();
                                    },
                                    activeColor: AppTheme.successGreen,
                                    activeTrackColor: AppTheme.successGreen.withOpacity(0.4),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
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
              childAspectRatio: 1.3,
              children: [
                _buildActionCard(
                  '菜品管理',
                  Icons.restaurant_menu,
                  AppTheme.primaryOrange,
                  () {
                    context.go('/merchant/dishes');
                  },
                ),
                _buildActionCard(
                  '订单管理',
                  Icons.list_alt,
                  AppTheme.successGreen,
                  () {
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MerchantProfilePage(),
                      ),
                    );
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

  Future<void> _toggleShopStatus() async {
    if (_shop == null) return;
    
    final currentStatus = _shop!['status'] ?? 'pending';
    final newStatus = currentStatus == 'active' ? 'closed' : 'active';
    
    try {
      final resp = await ApiService.toggleMerchantShopStatus(newStatus);
      if (resp.data['ok'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(newStatus == 'active' ? '已开始营业' : '已打烊'),
              backgroundColor: AppTheme.successGreen,
            ),
          );
        }
        await _loadStats();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(resp.data['message'] ?? '操作失败')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('操作失败: $e')),
        );
      }
    }
  }

  Future<void> _loadStats() async {
    setState(() {
      _loadingStats = true;
    });
    try {
      debugPrint('开始加载店铺数据...');
      
      final shopResp = await ApiService.getMerchantShop();
      debugPrint('店铺响应: ${shopResp.data}');
      
      if (shopResp.data['ok'] == true) {
        final d = shopResp.data['data'];
        if (d is Map) {
          _shop = Map<String, dynamic>.from(d);
          debugPrint('店铺状态: ${_shop!['status']}');
        }
      } else {
        debugPrint('获取店铺信息失败: ${shopResp.data['message']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('获取店铺信息失败')),
          );
        }
      }

      final ordersResp = await ApiService.getMerchantOrders();
      debugPrint('订单响应: ${ordersResp.data}');
      
      if (ordersResp.data['ok'] == true) {
        final body = ordersResp.data['data'];
        List rows = [];
        if (body is List)
          rows = body;
        else if (body is Map)
          rows = body['data'] ?? [];
        
        debugPrint('订单数量: ${rows.length}');
        
        final now = DateTime.now();
        int todayCount = 0;
        double todayRevenue = 0.0;
        int pending = 0;
        int completed = 0;
        for (final item in rows) {
          try {
            if (item == null) continue;
            final o = item is Map ? Map<String, dynamic>.from(item) : {};
            final createdStr =
                (o['create_time'] ?? o['created_at'] ?? o['createdAt'] ?? '')
                    .toString();
            DateTime? created;
            if (createdStr.isNotEmpty) created = DateTime.tryParse(createdStr);

            String status = '';
            if (o['status'] != null) status = o['status'].toString();
            if ((status == '' || status == null) && o['order'] is Map) {
              status = (o['order']['status'] ?? '').toString();
            }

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

        debugPrint('统计数据: 订单=$todayCount, 收入=$todayRevenue, 待处理=$pending, 完成=$completed');

        setState(() {
          _todayOrders = todayCount;
          _todayRevenue = todayRevenue;
          _pendingOrders = pending;
          _completionRate = (todayCount > 0) ? (completed / todayCount) : 0.0;
        });
      } else {
        debugPrint('获取订单失败: ${ordersResp.data['message']}');
      }
    } catch (e) {
      debugPrint('加载统计数据异常: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载数据失败: $e')),
        );
      }
    } finally {
      setState(() {
        _loadingStats = false;
      });
    }
  }
}
