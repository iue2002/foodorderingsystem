import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/dish_provider.dart';
import 'providers/order_provider.dart';
import 'providers/address_provider.dart';
import 'providers/review_provider.dart';
import 'providers/admin_provider.dart';
import 'services/router_service.dart';
import 'services/api.dart';
import 'services/state_monitor.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化API服务
  ApiService.setupInterceptors();
  // 仅在移动端调用 SystemChrome，Web/桌面跳过以避免 binaryMessenger 报错
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 检测当前是否为移动平台（排除 Web）
    final bool isMobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (isMobile) {
      return const _MobileApp();
    }

    return const _DesktopWebApp();
  }
}

/// 移动端：全屏自适应
class _MobileApp extends StatelessWidget {
  const _MobileApp();

  @override
  Widget build(BuildContext context) {
    return _AppContent(isMobile: true);
  }
}

/// 桌面/Web端：固定手机尺寸居中显示
class _DesktopWebApp extends StatelessWidget {
  const _DesktopWebApp();

  @override
  Widget build(BuildContext context) {
    return const _AppContent(isMobile: false);
  }
}

/// 固定尺寸的手机容器
class _PhoneContainer extends StatelessWidget {
  final Widget child;

  const _PhoneContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const phoneWidth = 390.0;
        const phoneHeight = 844.0;

        double displayWidth = phoneWidth;
        double displayHeight = phoneHeight;

        if (constraints.maxWidth < phoneWidth ||
            constraints.maxHeight < phoneHeight) {
          final scaleX = constraints.maxWidth / phoneWidth;
          final scaleY = constraints.maxHeight / phoneHeight;
          final scale = scaleX < scaleY ? scaleX : scaleY;
          displayWidth = phoneWidth * scale;
          displayHeight = phoneHeight * scale;
        }

        return Container(
          width: displayWidth,
          height: displayHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.0),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 40,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

/// 应用内容主体
class _AppContent extends StatelessWidget {
  final bool isMobile;

  const _AppContent({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => DishProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => AddressProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: Builder(
        builder: (context) {
          final authProvider = Provider.of<AuthProvider>(
            context,
            listen: false,
          );

          final router = RouterService.createRouter(authProvider);

          // 调试 - 已注释以减少控制台输出
          // assert(() {
          //   WidgetsBinding.instance.addPostFrameCallback((_) {
          //     debugPrint(
          //       '=== Debug Info (${isMobile ? "Mobile" : "Desktop/Web"}) ===',
          //     );
          //     debugPrint('Screen Width: ${MediaQuery.of(context).size.width}');
          //     debugPrint(
          //       'Screen Height: ${MediaQuery.of(context).size.height}',
          //     );
          //   });
          //   return true;
          // }());

          // 启动全局状态监听器：仅在后端数据发生实际变化时才刷新前端
          WidgetsBinding.instance.addPostFrameCallback((_) {
            StateMonitor.instance.start(context);
          });

          return MaterialApp.router(
            title: '阿卜点餐',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.material,
            // 强制使用亮色主题，禁用深色模式自动切换
            themeMode: ThemeMode.light,
            routerConfig: router,
            builder: (context, child) {
              if (isMobile) return child!;
              return Scaffold(
                backgroundColor: const Color(0xFFE8E8E8),
                body: Center(child: _PhoneContainer(child: child!)),
              );
            },
          );
        },
      ),
    );
  }
}
