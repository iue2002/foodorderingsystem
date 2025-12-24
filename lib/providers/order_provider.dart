import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
// removed unused import
import '../services/api.dart';
import '../services/auth_service.dart';
import '../utils/toast_utils.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  List<OrderModel> _userOrders = [];
  OrderModel? _currentOrder;
  bool _isLoading = false;
  bool _isCreatingOrder = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalOrders = 0;
  bool _hasMore = true;
  StreamController<List<OrderModel>>? _orderStreamController;

  // Getters
  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<OrderModel> get userOrders => List.unmodifiable(_userOrders);
  OrderModel? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  bool get isCreatingOrder => _isCreatingOrder;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;
  int get currentPage => _currentPage;
  int get totalOrders => _totalOrders;
  bool get hasMore => _hasMore;

  // 清除错误信息
  void clearError() {
    _errorMessage = null;
  }

  // 重置状态
  void resetState() {
    _orders.clear();
    _userOrders.clear();
    _currentOrder = null;
    _currentPage = 1;
    _totalOrders = 0;
    _hasMore = true;
    _errorMessage = null;
  }

  // 获取当前用户ID
  Future<int?> _getCurrentUserId() async {
    return await AuthService.getCurrentUserId();
  }

  // 创建订单
  Future<bool> createOrder({
    required List<Map<String, dynamic>> items,
    String? couponCode,
  }) async {
    if (_isCreatingOrder) return false;

    try {
      _isCreatingOrder = true;
      _errorMessage = null;

      final response = await ApiService.createOrder(
        items: items,
        couponCode: couponCode,
      );

      if (response.data['ok'] == true) {
        final orderId = response.data['id'];
        final discount = response.data['discount'] ?? 0.0;

        // 获取订单详情
        final orderDetail = await getOrderDetail(orderId);
        if (orderDetail != null) {
          _currentOrder = orderDetail;

          // 添加到用户订单列表
          _userOrders.insert(0, orderDetail);

          ToastUtils.showSuccess(
            '订单创建成功${discount > 0 ? '，优惠 ¥${discount.toStringAsFixed(2)}' : ''}',
          );
          return true;
        }
        return false;
      } else {
        _errorMessage = response.data['message'] ?? '创建订单失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isCreatingOrder = false;
    }
  }

  // 获取订单详情
  Future<OrderModel?> getOrderDetail(int orderId) async {
    try {
      _isLoading = true;
      _errorMessage = null;

      final response = await ApiService.getOrderDetail(orderId);

      if (response.data['ok'] == true) {
        final orderData = response.data['order'];
        final order = OrderModel.fromJson(orderData);

        _currentOrder = order;

        // 更新列表中的订单信息
        _updateOrderInList(order);

        return order;
      } else {
        _errorMessage = response.data['message'] ?? '获取订单详情失败';
        ToastUtils.showError(_errorMessage!);
        return null;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return null;
    } finally {
      _isLoading = false;
    }
  }

  // 获取用户订单列表
  Future<bool> loadUserOrders({
    bool refresh = false,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      final userId = await _getCurrentUserId();
      if (userId == null) {
        _errorMessage = '用户未登录';
        return false;
      }

      if (refresh) {
        _currentPage = 1;
        _hasMore = true;
        _userOrders.clear();
      }

      final response = await ApiService.getUserOrders(
        userId,
        page: loadMore ? _currentPage + 1 : page,
        limit: limit,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> ordersData = response.data['orders'] ?? [];
        final List<OrderModel> newOrders = ordersData
            .map((json) => OrderModel.fromJson(json))
            .toList();

        if (loadMore) {
          _userOrders.addAll(newOrders);
          _currentPage++;
        } else {
          _userOrders = newOrders;
          _currentPage = page;
        }

        _totalOrders = response.data['total'] ?? _userOrders.length;
        _hasMore =
            newOrders.length >= limit && _userOrders.length < _totalOrders;

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取订单列表失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // 管理员：获取所有订单
  Future<bool> loadAllOrders({
    bool refresh = false,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      if (refresh) {
        _currentPage = 1;
        _hasMore = true;
        _orders.clear();
      }

      final response = await ApiService.getAllOrders(
        page: loadMore ? _currentPage + 1 : page,
        limit: limit,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> ordersData = response.data['orders'] ?? [];
        final List<OrderModel> newOrders = ordersData
            .map((json) => OrderModel.fromJson(json))
            .toList();

        if (loadMore) {
          _orders.addAll(newOrders);
          _currentPage++;
        } else {
          _orders = newOrders;
          _currentPage = page;
        }

        _totalOrders = response.data['total'] ?? _orders.length;
        _hasMore = newOrders.length >= limit && _orders.length < _totalOrders;

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取订单列表失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoading = false;
    }
  }

  // 更新订单状态
  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      _errorMessage = null;

      final response = await ApiService.updateOrderStatus(orderId, status);

      if (response.data['ok'] == true) {
        // 更新本地缓存
        _updateOrderStatusInList(orderId, status);

        if (_currentOrder?.id == orderId) {
          _currentOrder = _currentOrder!.copyWith(status: status);
        }

        ToastUtils.showSuccess('订单状态已更新');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '更新订单状态失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 加载更多用户订单
  Future<bool> loadMoreUserOrders() async {
    if (!_hasMore || _isLoading) return false;
    return await loadUserOrders(loadMore: true);
  }

  // 加载更多所有订单
  Future<bool> loadMoreAllOrders() async {
    if (!_hasMore || _isLoading) return false;
    return await loadAllOrders(loadMore: true);
  }

  // 刷新订单列表
  Future<bool> refreshOrders({bool isUserOrders = true}) async {
    if (isUserOrders) {
      return await loadUserOrders(refresh: true);
    } else {
      return await loadAllOrders(refresh: true);
    }
  }

  // 获取指定状态的订单
  List<OrderModel> getOrdersByStatus(
    String status, {
    bool isUserOrders = true,
  }) {
    final orders = isUserOrders ? _userOrders : _orders;
    return orders.where((order) => order.status == status).toList();
  }

  // 获取订单数量统计
  Map<String, int> getOrderStatusCount({bool isUserOrders = true}) {
    final orders = isUserOrders ? _userOrders : _orders;
    final Map<String, int> statusCount = {};

    for (final order in orders) {
      statusCount[order.status] = (statusCount[order.status] ?? 0) + 1;
    }

    return statusCount;
  }

  // 根据ID查找订单
  OrderModel? findOrderById(int orderId, {bool isUserOrders = true}) {
    final orders = isUserOrders ? _userOrders : _orders;
    try {
      return orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  // 取消订单
  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    return await updateOrderStatus(orderId, 'cancelled');
  }

  // 确认收货
  Future<bool> confirmOrder(int orderId) async {
    return await updateOrderStatus(orderId, 'finished');
  }

  // 支付订单
  Future<bool> payOrder(int orderId) async {
    return await updateOrderStatus(orderId, 'paid');
  }

  // 私有方法：更新列表中的订单信息
  void _updateOrderInList(OrderModel order) {
    // 更新用户订单列表
    final userIndex = _userOrders.indexWhere((o) => o.id == order.id);
    if (userIndex != -1) {
      _userOrders[userIndex] = order;
    } else {
      _userOrders.insert(0, order);
    }

    // 更新管理员订单列表
    final adminIndex = _orders.indexWhere((o) => o.id == order.id);
    if (adminIndex != -1) {
      _orders[adminIndex] = order;
    } else {
      _orders.insert(0, order);
    }
  }

  // 私有方法：更新列表中的订单状态
  void _updateOrderStatusInList(int orderId, String status) {
    // 更新用户订单列表
    final userIndex = _userOrders.indexWhere((o) => o.id == orderId);
    if (userIndex != -1) {
      _userOrders[userIndex] = _userOrders[userIndex].copyWith(status: status);
    }

    // 更新管理员订单列表
    final adminIndex = _orders.indexWhere((o) => o.id == orderId);
    if (adminIndex != -1) {
      _orders[adminIndex] = _orders[adminIndex].copyWith(status: status);
    }
  }

  // 计算订单总金额（包括优惠）
  double calculateOrderTotal(OrderModel order) {
    double total = double.parse(order.totalPrice);

    // 如果有优惠，减去优惠金额
    if (order.discountAmount != null) {
      total -= double.parse(order.discountAmount!);
    }

    return total > 0 ? total : 0.0;
  }

  // 获取状态显示文本
  String getStatusText(String status) {
    switch (status) {
      case 'pending':
        return '待支付';
      case 'paid':
        return '待处理';
      case 'processing':
        return '制作中';
      case 'delivering':
        return '配送中';
      case 'finished':
        return '已完成';
      case 'cancelled':
        return '已取消';
      default:
        return '未知状态';
    }
  }

  // 获取状态颜色
  String getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return '#FF9500'; // 橙色
      case 'paid':
      case 'processing':
        return '#007AFF'; // 蓝色
      case 'delivering':
        return '#34C759'; // 绿色
      case 'finished':
        return '#8E8E93'; // 灰色
      case 'cancelled':
        return '#FF3B30'; // 红色
      default:
        return '#8E8E93'; // 灰色
    }
  }

  // 清空当前订单
  void clearCurrentOrder() {
    _currentOrder = null;
  }

  // 释放资源
  @override
  void dispose() {
    _orderStreamController?.close();
    _orderStreamController = null;
    super.dispose();
  }
}
