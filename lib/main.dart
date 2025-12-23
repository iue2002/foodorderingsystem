import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'providers/cart_provider.dart';
import 'pages/home/dish_list_page.dart';
import 'pages/auth/login_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => CartProvider())],
      child: CupertinoApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.cupertino,
        home: const DishListPage(),
        routes: {'/login': (_) => const LoginPage()},
      ),
    );
  }
}
