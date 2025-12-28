import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/home/user_home_page.dart';
import '../pages/merchant/merchant_home_page.dart';
import '../pages/merchant/merchant_dishes_page.dart';
import '../pages/merchant/merchant_orders_page.dart';
import '../pages/merchant/merchant_profile_page.dart';
import '../pages/merchant/merchant_me_page.dart';
import '../pages/merchant/merchant_shop_page.dart';
import '../pages/admin/admin_home_page.dart';
import '../pages/admin/settings_page.dart';
import '../pages/admin/user_management_page.dart';
import '../pages/admin/merchants_management_page.dart';
import '../pages/admin/orders_management_page.dart';
import '../pages/admin/dishes_management_page.dart';
import '../pages/admin/merchants_pending_page.dart';
import '../pages/cart/cart_page.dart';
import '../pages/checkout/checkout_page.dart';
import '../pages/order/order_detail_page.dart';
import '../pages/payment/payment_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/profile/orders_list_page.dart';
import '../pages/profile/address_list_page.dart';
import '../widgets/splash_screen.dart';

class RouterService {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      // 将初始路由改为登录页，避免在 Activity/窗口重建时自动回到 Splash 导致循环跳转
      initialLocation: '/login',
      debugLogDiagnostics: false,
      redirect: (context, state) {
        final isLoggedIn = authProvider.isLoggedIn;
        // 临时调试已注释，如需排查路由问题可取消注释
        // debugPrint('Router redirect -> path=${state.uri.path} isLoggedIn=$isLoggedIn isAdmin=${authProvider.isAdmin} isMerchant=${authProvider.isMerchant} isLoading=${authProvider.isLoading}');

        // 如果认证还在初始化（例如从持久存储读取 token），不要进行重定向，
        // 否则可能在系统触发重绘/重建（如键盘弹出）时导致不必要的路由跳转循环。
        if (authProvider.isLoading) {
          return null;
        }

        final isLoggingIn =
            state.uri.path == '/login' || state.uri.path == '/register';
        final isSplash = state.uri.path == '/splash';

        // 如果已经在登录/注册页，且未登录，保持当前位置，不要重定向
        if (isLoggingIn && !isLoggedIn) {
          return null;
        }

        // 如果在登录/注册页但已登录，跳转到对应主页
        if (isLoggingIn && isLoggedIn) {
          if (authProvider.isAdmin) return '/admin';
          if (authProvider.isMerchant) return '/merchant';
          return '/user';
        }

        // Only redirect to login if we're not already on a login/register page
        if (!isLoggedIn && !isLoggingIn) {
          return '/login';
        }

        if (isLoggedIn) {
          final currentLocation = state.uri.path;
          if (currentLocation.startsWith('/admin') &&
              !authProvider.canAccessAdmin) {
            return authProvider.isMerchant ? '/merchant' : '/user';
          }
          if (currentLocation.startsWith('/merchant') &&
              !authProvider.canAccessMerchant) {
            return '/user';
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage(),
        ),

        ShellRoute(
          builder: (context, state, child) => UserMainLayout(child: child),
          routes: [
            GoRoute(
              path: '/user',
              builder: (context, state) => const UserHomePage(),
              routes: [
                GoRoute(
                  path: 'cart',
                  builder: (context, state) => const CartPage(),
                ),
                GoRoute(
                  path: 'checkout',
                  builder: (context, state) => const CheckoutPage(),
                ),
                GoRoute(
                  path: 'order/:id',
                  builder: (context, state) {
                    final orderId = int.tryParse(
                      state.pathParameters['id'] ?? '',
                    );
                    return OrderDetailPage(orderId: orderId!);
                  },
                ),
                GoRoute(
                  path: 'payment/:id',
                  builder: (context, state) {
                    final orderId = int.tryParse(
                      state.pathParameters['id'] ?? '',
                    );
                    return PaymentPage(orderId: orderId!);
                  },
                ),
                GoRoute(
                  path: 'profile',
                  builder: (context, state) => const ProfilePage(),
                  routes: [
                    GoRoute(
                      path: 'orders',
                      builder: (context, state) => const OrdersListPage(),
                    ),
                    GoRoute(
                      path: 'addresses',
                      builder: (context, state) => const AddressListPage(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),

        ShellRoute(
          builder: (context, state, child) => MerchantMainLayout(child: child),
          routes: [
            GoRoute(
              path: '/merchant',
              builder: (context, state) => const MerchantHomePage(),
              routes: [
                GoRoute(
                  path: 'dishes',
                  builder: (context, state) => const MerchantDishesPage(),
                ),
                GoRoute(
                  path: 'orders',
                  builder: (context, state) => const MerchantOrdersPage(),
                ),
                GoRoute(
                  path: 'profile',
                  builder: (context, state) => const MerchantProfilePage(),
                ),
                GoRoute(
                  path: 'me',
                  builder: (context, state) => const MerchantMePage(),
                ),
                GoRoute(
                  path: 'shop',
                  builder: (context, state) => const MerchantShopPage(),
                ),
              ],
            ),
          ],
        ),

        ShellRoute(
          builder: (context, state, child) => AdminMainLayout(child: child),
          routes: [
            GoRoute(
              path: '/admin',
              builder: (context, state) => const AdminHomePage(),
              routes: [
                GoRoute(
                  path: 'users',
                  builder: (context, state) => const UserManagementPage(),
                ),
                GoRoute(
                  path: 'merchants-pending',
                  builder: (context, state) => const MerchantsPendingPage(),
                ),
                GoRoute(
                  path: 'merchants',
                  builder: (context, state) => const MerchantsManagementPage(),
                ),
                GoRoute(
                  path: 'dishes',
                  builder: (context, state) => const DishesManagementPage(),
                ),
                GoRoute(
                  path: 'orders',
                  builder: (context, state) => const OrdersManagementPage(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const AdminSettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// 临时占位组件，后续会实现
class UserMainLayout extends StatelessWidget {
  final Widget child;
  const UserMainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        // 取消点击波纹效果
        enableFeedback: false,
        // 禁止水波纹
        elevation: 0,
        currentIndex: _getSelectedIndex(location),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: '订单'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/user');
              break;
            case 1:
              context.go('/user/profile/orders');
              break;
            case 2:
              context.go('/user/profile');
              break;
          }
        },
      ),
    );
  }

  int _getSelectedIndex(String path) {
    if (path == '/user' || path == '/user/') return 0;
    if (path.startsWith('/user/profile/orders')) return 1;
    if (path.startsWith('/user/profile')) return 2;
    return 0;
  }
}

class MerchantMainLayout extends StatelessWidget {
  final Widget child;
  const MerchantMainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        enableFeedback: false,
        elevation: 0,
        backgroundColor: AppTheme.surface,
        currentIndex: _getSelectedIndex(location),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: '概览'),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: '菜品',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: '订单'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/merchant');
              break;
            case 1:
              context.go('/merchant/dishes');
              break;
            case 2:
              context.go('/merchant/orders');
              break;
            case 3:
              context.go('/merchant/me');
              break;
          }
        },
      ),
    );
  }

  int _getSelectedIndex(String path) {
    if (path == '/merchant' || path == '/merchant/') return 0;
    if (path == '/merchant/dishes') return 1;
    if (path == '/merchant/orders') return 2;
    if (path == '/merchant/me' || path == '/merchant/profile') return 3;
    return 0;
  }
}

class AdminMainLayout extends StatefulWidget {
  final Widget child;
  const AdminMainLayout({super.key, required this.child});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  PageController? _pageController;
  final List<Widget> _pages = [
    const AdminHomePage(),
    const MerchantsPendingPage(),
    const DishesManagementPage(),
    const AdminSettingsPage(),
  ];
  String _currentPath = '';
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final location = GoRouterState.of(context).uri.path;
    
    // 首次初始化 PageController
    if (!_isInitialized) {
      _currentPath = location;
      final idx = _getSelectedIndex(location);
      _pageController = PageController(initialPage: idx);
      _isInitialized = true;
      return;
    }
    
    // 只在路径真正变化时才更新 PageView，避免重复触发
    if (_currentPath != location) {
      _currentPath = location;
      final idx = _getSelectedIndex(location);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController?.hasClients ?? false) {
          _pageController!.jumpToPage(idx);
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
  }

  void _onTap(int index) {
    // 先更新路由，PageView 会在 didChangeDependencies 中自动同步
    switch (index) {
      case 0:
        context.go('/admin');
        break;
      case 1:
        context.go('/admin/merchants-pending');
        break;
      case 2:
        context.go('/admin/dishes');
        break;
      case 3:
        context.go('/admin/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _getSelectedIndex(GoRouterState.of(context).uri.path);

    return Scaffold(
      body: _pageController == null
          ? const SizedBox.shrink()
          : PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: _pages,
            ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        enableFeedback: false,
        elevation: 0,
        currentIndex: selected,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: '概览'),
          BottomNavigationBarItem(icon: Icon(Icons.how_to_reg), label: '商家审核'),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: '菜品管理',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        onTap: _onTap,
      ),
    );
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  int _getSelectedIndex(String path) {
    if (path == '/admin' || path == '/admin/') return 0;
    if (path == '/admin/merchants-pending') return 1;
    if (path == '/admin/dishes') return 2;
    if (path == '/admin/settings') return 3;
    return 0;
  }
}

// 占位组件已移除；使用各自页面文件中的真实实现。
