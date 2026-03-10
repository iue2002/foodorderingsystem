import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'api.dart';
import '../providers/dish_provider.dart';
import '../providers/order_provider.dart';
import 'auth_service.dart';

class StateMonitor {
  StateMonitor._internal();

  static final StateMonitor instance = StateMonitor._internal();

  Timer? _timer;
  String? _signature;
  Duration interval = const Duration(seconds: 10);
  bool _running = false;

  void start(BuildContext context, {Duration? checkInterval}) {
    if (_running) return;
    if (checkInterval != null) interval = checkInterval;
    _running = true;
    // 第一次立即检查一次
    _checkAndRefreshIfNeeded(context);
    _timer = Timer.periodic(interval, (_) => _checkAndRefreshIfNeeded(context));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _running = false;
  }

  Future<void> _checkAndRefreshIfNeeded(BuildContext context) async {
    try {
      final resp = await ApiService.getDishes(page: 1, limit: 1);
      if (resp.data['ok'] != true) return;

      final total = resp.data['total'] ?? 0;
      String latest = '';
      final data = resp.data['data'] as List?;
      if (data != null && data.isNotEmpty) {
        final item = data[0] as Map<String, dynamic>;
        latest = (item['create_time'] ?? item['id']?.toString() ?? '')
            .toString();
      }

      final sig = '$total|$latest';
      if (_signature == sig) return; // 未变化，不刷新

      // 发生了变化，更新签名并刷新关键 provider
      _signature = sig;

      final dishProvider = Provider.of<DishProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      // 并行刷新（不阻塞检查循环）
      unawaited(dishProvider.refreshDishes());

      final userId = await AuthService.getCurrentUserId();
      if (userId != null) {
        unawaited(orderProvider.refreshOrders(isUserOrders: true));
      }
    } catch (e) {
      // 忽略短暂网络错误
      // debugPrint('StateMonitor error: $e');
    }
  }
}
