import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../providers/admin_provider.dart';
import 'user_management_page.dart';
import 'merchants_management_page.dart';
import 'orders_management_page.dart';
import 'dishes_management_page.dart';
import 'settings_page.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // 延迟到首帧后调用，确保 context 可用
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final admin = Provider.of<AdminProvider>(context, listen: false);
      // 并行加载所需的后台数据
      admin.loadUsers(refresh: true);
      admin.loadRevenueStats();
      admin.loadSalesStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('管理后台'),
        backgroundColor: AppTheme.surface,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // 通知中心
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 平台概览
            _buildSectionTitle('平台概览'),
            const SizedBox(height: 12),

            // 统计卡片（整合到一个标签里）
            _buildOverviewStatsCard(admin),

            const SizedBox(height: 24),

            // 管理功能
            _buildSectionTitle('管理功能'),
            const SizedBox(height: 12),

            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
              children: [
                _buildManagementCard(
                  '消费者管理',
                  Icons.people_alt,
                  AppTheme.primaryOrange,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserManagementPage(),
                      ),
                    );
                  },
                ),
                _buildManagementCard(
                  '商家管理',
                  Icons.storefront,
                  AppTheme.successGreen,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MerchantsManagementPage(),
                      ),
                    );
                  },
                ),
                _buildManagementCard(
                  '订单管理',
                  Icons.list_alt,
                  AppTheme.infoBlue,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrdersManagementPage(),
                      ),
                    );
                  },
                ),
                _buildManagementCard(
                  '菜品管理',
                  Icons.restaurant_menu,
                  AppTheme.warningYellow,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DishesManagementPage(),
                      ),
                    );
                  },
                ),
                _buildManagementCard(
                  '订单纠纷',
                  Icons.report_problem,
                  AppTheme.errorRed,
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('功能开发中')),
                    );
                  },
                ),
              ],
            ),

            // 最新动态 已移除

            // 底部间距，防止底部导航栏遮挡内容
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewStatsCard(AdminProvider admin) {
    final totalUsers = admin.users.length;
    final adminCount = admin.getUsersByRole('admin').length;
    final merchantCount = admin.getUsersByRole('merchant').length;
    final customerCount = admin.getUsersByRole('customer').length;
    final totalOrders = admin.getTotalOrders();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  color: AppTheme.primaryOrange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '平台数据',
                  style: const TextStyle(
                    fontSize: AppTheme.fontSizeMedium,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatRow('总用户数', totalUsers, Icons.people),
            const SizedBox(height: 8),
            _buildStatRow('管理员', adminCount, Icons.admin_panel_settings),
            const SizedBox(height: 8),
            _buildStatRow('商家', merchantCount, Icons.store),
            const SizedBox(height: 8),
            _buildStatRow('消费者', customerCount, Icons.person),
            const SizedBox(height: 8),
            _buildStatRow('订单总数', totalOrders, Icons.receipt_long),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: AppTheme.fontSizeSmall,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: AppTheme.fontSizeMedium,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildManagementCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppTheme.fontSizeSmall,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 可缩放的分区标题，防止在窄宽度下文字换行过长或被压缩成竖排
  Widget _buildSectionTitle(String text) {
    // 使用固定高度的容器 + FittedBox 保证标题在固定区域内自适应缩放
    const titleHeight = 48.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: titleHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeXXLarge,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
