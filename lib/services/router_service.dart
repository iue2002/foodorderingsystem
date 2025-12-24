import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/home/user_home_page.dart';
import '../pages/merchant/merchant_home_page.dart';
import '../pages/admin/admin_home_page.dart';
import '../pages/admin/settings_page.dart';
import '../pages/cart/cart_page.dart';
import '../pages/checkout/checkout_page.dart';
import '../pages/order/order_detail_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/profile/orders_list_page.dart';
import '../widgets/splash_screen.dart';

class RouterService {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/splash',
      debugLogDiagnostics: true,
      redirect: (context, state) {
        final isLoggedIn = authProvider.isLoggedIn;
        final isLoggingIn =
            state.uri.path == '/login' || state.uri.path == '/register';
        final isSplash = state.uri.path == '/splash';

        if (isSplash) return null;

        if (!isLoggedIn && !isLoggingIn) return '/login';

        if (isLoggedIn && isLoggingIn) {
          if (authProvider.isAdmin) return '/admin';
          if (authProvider.isMerchant) return '/merchant';
          return '/user';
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
                  path: 'profile',
                  builder: (context, state) => const ProfilePage(),
                  routes: [
                    GoRoute(
                      path: 'orders',
                      builder: (context, state) => const OrdersListPage(),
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
                  builder: (context, state) => const AdminUsersPage(),
                ),
                GoRoute(
                  path: 'merchants',
                  builder: (context, state) => const AdminMerchantsPage(),
                ),
                GoRoute(
                  path: 'orders',
                  builder: (context, state) => const AdminOrdersPage(),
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
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: '购物车',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: '订单'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: '我的'),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/user');
              break;
            case 1:
              context.go('/user/cart');
              break;
            case 2:
              context.go('/user/profile/orders');
              break;
            case 3:
              context.go('/user/profile');
              break;
          }
        },
      ),
    );
  }

  int _getSelectedIndex(String path) {
    if (path == '/user' || path == '/user/') return 0;
    if (path == '/user/cart') return 1;
    if (path.startsWith('/user/profile/orders')) return 2;
    if (path.startsWith('/user/profile')) return 3;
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
              context.go('/merchant/profile');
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
    if (path == '/merchant/profile') return 3;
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
    const AdminSettingsPage(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final location = GoRouterState.of(context).uri.path;
    final idx = _getSelectedIndex(location);
    if (_pageController == null) {
      _pageController = PageController(initialPage: idx);
    } else {
      // sync if route changed externally
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController?.hasClients ?? false)
          _pageController!.jumpToPage(idx);
      });
    }
  }

  void _onTap(int index) {
    // animate PageView then update route
    _pageController
        ?.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        )
        .then((_) {
          switch (index) {
            case 0:
              context.go('/admin');
              break;
            case 1:
              context.go('/admin/settings');
              break;
          }
        });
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
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: '系统设置'),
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
    if (path == '/admin/settings') return 1;
    return 0;
  }
}

// 占位页面组件
class MerchantDishesPage extends StatelessWidget {
  const MerchantDishesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('商家菜品管理'));
  }
}

class MerchantOrdersPage extends StatelessWidget {
  const MerchantOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('商家订单管理'));
  }
}

class MerchantProfilePage extends StatelessWidget {
  const MerchantProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('商家个人中心'));
  }
}

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('用户管理'));
  }
}

class AdminMerchantsPage extends StatelessWidget {
  const AdminMerchantsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('商家管理'));
  }
}

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('订单管理'));
  }
}

class AdminStatsPage extends StatelessWidget {
  const AdminStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('统计分析'));
  }
}
