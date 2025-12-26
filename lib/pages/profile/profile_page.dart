import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/upload_service.dart';
import '../../widgets/adaptive_image.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isUploadingAvatar = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('我的'),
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
            _buildUserInfoCard(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildMenuItems(),
            // 底部间距，防止底部导航栏遮挡内容
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoCard() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // 头像
            GestureDetector(
              onTap: () async {
                setState(() => isUploadingAvatar = true);
                try {
                  final url = await UploadService.pickAndUploadImage(
                    type: 'avatars',
                  );
                  if (url != null && mounted) {
                    await authProvider.updateAvatar(url);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('头像更新成功')),
                      );
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('上传失败: $e')),
                    );
                  }
                } finally {
                  if (mounted) setState(() => isUploadingAvatar = false);
                }
              },
              child: Stack(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                    ),
                    child: user?.avatar != null && (user!.avatar as String).isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                            child: AdaptiveImage(
                              url: user.avatar,
                              width: 60,
                              height: 60,
                              borderRadius: 0,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            Icons.person,
                            size: 30,
                            color: AppTheme.primaryOrange,
                          ),
                  ),
                  if (isUploadingAvatar)
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ),
                  // 摄像机图标提示
                  if (!isUploadingAvatar)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryOrange,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 16),

            // 用户信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.username ?? '用户',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeXLarge,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.phone ?? '',
                    style: const TextStyle(
                      fontSize: AppTheme.fontSizeMedium,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (user?.role == 'merchant')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryOrange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      ),
                      child: const Text(
                        '商家',
                        style: TextStyle(
                          fontSize: AppTheme.fontSizeSmall,
                          color: AppTheme.primaryOrange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _buildQuickActionItem(
                '待付款',
                '2',
                Icons.pending_actions,
                AppTheme.warningYellow,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppTheme.border,
            ),
            Expanded(
              child: _buildQuickActionItem(
                '待收货',
                '1',
                Icons.local_shipping,
                AppTheme.infoBlue,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppTheme.border,
            ),
            Expanded(
              child: _buildQuickActionItem(
                '待评价',
                '3',
                Icons.rate_review,
                AppTheme.successGreen,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: AppTheme.border,
            ),
            Expanded(
              child: _buildQuickActionItem(
                '退款/售后',
                '0',
                Icons.sync,
                AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionItem(
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      onTap: () {
        // 根据类型跳转到相应页面
        if (title.contains('订单')) {
          Navigator.pushNamed(context, '/user/profile/orders');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            _QuickActionItemIcon(count: count, icon: icon, color: color),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: AppTheme.fontSizeSmall, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    return Card(
      child: Column(
        children: [
          _buildMenuItem('我的订单', Icons.receipt_long, () {
            Navigator.pushNamed(context, '/user/profile/orders');
          }),
          _buildMenuItem('我的收藏', Icons.favorite, () {}),
          _buildMenuItem('收货地址', Icons.location_on, () {}),
          _buildMenuItem('优惠券', Icons.local_offer, () {}),
          _buildMenuItem('客服中心', Icons.headset_mic, () {}),
          _buildMenuItem('关于我们', Icons.info, () {}),
        ],
      ),
    );
  }

  Widget _buildMenuItem(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: AppTheme.fontSizeMedium, color: AppTheme.textPrimary),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppTheme.textSecondary,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionItemIcon extends StatelessWidget {
  final String count;
  final IconData icon;
  final Color color;

  const _QuickActionItemIcon({
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Icon(icon, size: 24, color: color),
        if (count != '0')
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppTheme.errorRed,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  count,
                  style: const TextStyle(
                    fontSize: AppTheme.fontSizeCaption,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
