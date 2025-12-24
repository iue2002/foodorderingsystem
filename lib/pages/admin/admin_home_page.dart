import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme.dart';
import '../../providers/admin_provider.dart';
import 'merchants_pending_page.dart';
import 'user_management_page.dart';
import 'merchants_management_page.dart';
import 'orders_management_page.dart';
import 'finance_page.dart';
import 'analytics_page.dart';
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
      admin.loadPendingMerchants();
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

            // 统计卡片（从后端获取）
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildOverviewCard(
                  '总用户数',
                  admin.totalUsers.toString(),
                  Icons.people,
                  AppTheme.primaryOrange,
                ),
                _buildOverviewCard(
                  '商家数',
                  admin.getUsersByRole('merchant').length.toString(),
                  Icons.store,
                  AppTheme.successGreen,
                ),
                _buildOverviewCard(
                  '待审核商家',
                  admin.pendingMerchants.length.toString(),
                  Icons.how_to_reg,
                  AppTheme.infoBlue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MerchantsPendingPage(),
                      ),
                    );
                  },
                ),
                _buildOverviewCard(
                  '总订单数',
                  admin.getTotalOrders().toString(),
                  Icons.receipt_long,
                  AppTheme.infoBlue,
                ),
                _buildOverviewCard(
                  '总收入',
                  '¥${admin.getTotalRevenue().toStringAsFixed(2)}',
                  Icons.attach_money,
                  AppTheme.warningYellow,
                ),
              ],
            ),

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
                  '用户管理',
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
                  '财务管理',
                  Icons.account_balance,
                  AppTheme.warningYellow,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FinancePage()),
                    );
                  },
                ),
                _buildManagementCard(
                  '数据分析',
                  Icons.analytics,
                  AppTheme.textSecondary,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AnalyticsPage()),
                    );
                  },
                ),
                _buildManagementCard(
                  '系统设置',
                  Icons.settings,
                  AppTheme.textSecondary,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminSettingsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),

            // 最新动态 已移除
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    final card = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: AppTheme.fontSizeSmall,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      return InkWell(onTap: onTap, child: card);
    }
    return card;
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
