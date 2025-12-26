import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:async/async.dart';
import '../theme.dart';
import '../pages/auth/login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  late CancelableOperation? _navigateOperation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();

    // 动画结束后自动跳转，使用CancelableOperation防止内存泄漏
    _navigateOperation = CancelableOperation.fromFuture(
      Future.delayed(const Duration(milliseconds: 1500)),
      onCancel: () => debugPrint('SplashScreen: Delayed navigation canceled due to widget disposal'),
    ).then((_) {
      debugPrint('SplashScreen: delayed navigate triggered (mounted=${mounted})');
      if (mounted) {
        _navigateToNext();
      }
    });
  }

  void _navigateToNext() async {
    // 这里应该检查登录状态，根据用户角色跳转到相应页面
    // 暂时先跳转到登录页面
    // 使用 go_router 的 API 进行路由跳转
    try {
      debugPrint('SplashScreen: _navigateToNext called, attempting GoRouter.go(/login)');
      GoRouter.of(context).go('/login');
    } catch (e) {
      debugPrint('SplashScreen: GoRouter.go failed: $e');
      // 回退到 Navigator 方式，使用显式页面构造避免依赖命名路由表
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _navigateOperation?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('SplashScreen: build() called');
    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo 区域
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Icon(
                      Icons.restaurant,
                      size: 60,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // 应用名称
                  Text(
                    '阿卜点餐',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                      fontFamily: 'PingFangSC',
                    ),
                  ),

                  const SizedBox(height: 8),

                  // 应用标语
                  Text(
                    '美味生活，一键送达',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                      fontFamily: 'PingFangSC',
                    ),
                  ),

                  const SizedBox(height: 48),

                  // 加载指示器
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryOrange,
                      ),
                    ),
                  ),
                ],
              ), // Column
            ), // ConstrainedBox
          ), // SingleChildScrollView
        ), // FadeTransition
      ), // Center
    );
  }
}
