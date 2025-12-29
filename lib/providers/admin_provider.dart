import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/api.dart';
import '../services/auth_service.dart';
import '../utils/toast_utils.dart';

class StatisticsModel {
  final String date;
  final double revenue;
  final int ordersCount;

  StatisticsModel({
    required this.date,
    required this.revenue,
    required this.ordersCount,
  });

  factory StatisticsModel.fromJson(Map<String, dynamic> json) {
    return StatisticsModel(
      date: json['day'] ?? json['date'],
      revenue: double.tryParse(json['revenue'].toString()) ?? 0.0,
      ordersCount: json['ordersCount'] ?? json['orders_count'] ?? 0,
    );
  }
}

class SalesRankingModel {
  final int dishId;
  final String dishName;
  final int totalQuantity;
  final double totalAmount;

  SalesRankingModel({
    required this.dishId,
    required this.dishName,
    required this.totalQuantity,
    required this.totalAmount,
  });

  factory SalesRankingModel.fromJson(Map<String, dynamic> json) {
    return SalesRankingModel(
      dishId: json['dishId'] ?? json['dish_id'],
      dishName: json['dishName'] ?? json['dish_name'],
      totalQuantity: json['totalQuantity'] ?? json['total_quantity'],
      totalAmount: double.tryParse(json['totalAmount'].toString()) ?? 0.0,
    );
  }
}

class AdminProvider with ChangeNotifier {
  List<UserModel> _users = [];
  List<UserModel> _pendingMerchants = [];
  List<OrderModel> _orders = [];
  List<StatisticsModel> _revenueStats = [];
  List<SalesRankingModel> _salesRanking = [];
  bool _isLoading = false;
  bool _isUpdatingUser = false;
  bool _isLoadingStats = false;
  bool _isLoadingOrders = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalUsers = 0;
  int _totalOrders = 0;
  bool _hasMore = true;

  // Getters
  List<UserModel> get users => List.unmodifiable(_users);
  List<UserModel> get pendingMerchants => List.unmodifiable(_pendingMerchants);
  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<StatisticsModel> get revenueStats => List.unmodifiable(_revenueStats);
  List<SalesRankingModel> get salesRanking => List.unmodifiable(_salesRanking);
  bool get isLoading => _isLoading;
  bool get isUpdatingUser => _isUpdatingUser;
  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingOrders => _isLoadingOrders;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _users.isEmpty;
  bool get isNotEmpty => _users.isNotEmpty;
  int get currentPage => _currentPage;
  int get totalUsers => _totalUsers;
  int get totalOrders => _totalOrders;
  bool get hasMore => _hasMore;

  // 清除错误信息
  void clearError() {
    _errorMessage = null;
  }

  // 重置状态
  void resetState() {
    _users.clear();
    _revenueStats.clear();
    _salesRanking.clear();
    _currentPage = 1;
    _totalUsers = 0;
    _hasMore = true;
    _errorMessage = null;
  }

  // 获取用户列表
  Future<bool> loadUsers({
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
        _users.clear();
      }

      final response = await ApiService.getUsers(
        page: loadMore ? _currentPage + 1 : page,
        limit: limit,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> usersData = response.data['users'] ?? [];
        final List<UserModel> newUsers = usersData
            .map((json) => UserModel.fromJson(json))
            .toList();

        if (loadMore) {
          _users.addAll(newUsers);
          _currentPage++;
        } else {
          _users = newUsers;
          _currentPage = page;
        }

        _totalUsers = response.data['total'] ?? _users.length;
        _hasMore = newUsers.length >= limit && _users.length < _totalUsers;

        // 通知监听者更新 UI
        notifyListeners();

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取用户列表失败';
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

  // 更新用户角色
  Future<bool> updateUserRole(int userId, String role) async {
    if (_isUpdatingUser) return false;

    try {
      _isUpdatingUser = true;
      _errorMessage = null;

      final response = await ApiService.updateUserRole(userId, role);

      if (response.data['ok'] == true) {
        // 更新本地缓存
        final index = _users.indexWhere((user) => user.id == userId);
        if (index != -1) {
          _users[index] = _users[index].copyWith(role: role);
        }

        ToastUtils.showSuccess('用户角色更新成功');
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '更新用户角色失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isUpdatingUser = false;
    }
  }

  // 获取销售统计（按菜品）
  Future<bool> loadSalesStats({String? from, String? to, int top = 10}) async {
    if (_isLoadingStats) return false;

    try {
      _isLoadingStats = true;
      _errorMessage = null;

      final response = await ApiService.getSalesStats(
        from: from,
        to: to,
        top: top,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> salesData = response.data['data'] ?? [];
        _salesRanking = salesData
            .map((json) => SalesRankingModel.fromJson(json))
            .toList();

        // 通知监听者更新 UI
        notifyListeners();

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取销售统计失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoadingStats = false;
    }
  }

  // 获取收入统计（按天）
  Future<bool> loadRevenueStats({String? from, String? to}) async {
    if (_isLoadingStats) return false;

    try {
      _isLoadingStats = true;
      _errorMessage = null;

      final response = await ApiService.getRevenueStats(from: from, to: to);

      if (response.data['ok'] == true) {
        final List<dynamic> revenueData = response.data['data'] ?? [];
        _revenueStats = revenueData
            .map((json) => StatisticsModel.fromJson(json))
            .toList();

        // 通知监听者更新 UI
        notifyListeners();

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取收入统计失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isLoadingStats = false;
    }
  }

  // 获取待审核商家列表
  Future<bool> loadPendingMerchants() async {
    try {
      final response = await ApiService.getPendingMerchants();
      if (response.data['ok'] == true) {
        final List<dynamic> rows = response.data['data'] ?? [];
        _pendingMerchants = rows.map((j) {
          final map = j as Map<String, dynamic>;
          int? statusNum;
          final s = (map['status'] ?? '').toString();
          if (s == 'active')
            statusNum = 1;
          else if (s == 'locked')
            statusNum = 0;
          else if (s == 'pending')
            statusNum = 2;

          return UserModel(
            id: map['id'] ?? 0,
            username: map['username'] ?? '',
            phone: map['phone'],
            email: map['email'],
            avatar: map['avatar'],
            status: statusNum,
            lastLoginTime: null,
            role: map['role'] ?? 'merchant',
            createTime: map['create_time']?.toString() ?? '',
          );
        }).toList();
        notifyListeners();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '获取待审核商家失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 审核通过
  Future<bool> approvePendingMerchant(int userId) async {
    try {
      final response = await ApiService.approveMerchant(userId);
      if (response.data['ok'] == true) {
        _pendingMerchants.removeWhere((u) => u.id == userId);
        notifyListeners();
        ToastUtils.showSuccess('已通过商家申请');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '审核失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 拒绝申请
  Future<bool> rejectPendingMerchant(int userId, {String? reason}) async {
    try {
      final response = await ApiService.rejectMerchant(userId, reason: reason);
      if (response.data['ok'] == true) {
        _pendingMerchants.removeWhere((u) => u.id == userId);
        notifyListeners();
        ToastUtils.showSuccess('已拒绝商家申请');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '操作失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 加载更多用户
  Future<bool> loadMoreUsers() async {
    if (!_hasMore || _isLoading) return false;
    return await loadUsers(loadMore: true);
  }

  // 刷新用户列表
  Future<bool> refreshUsers() async {
    return await loadUsers(refresh: true);
  }

  // 根据角色筛选用户
  List<UserModel> getUsersByRole(String role) {
    return _users.where((user) => user.role == role).toList();
  }

  // 获取用户统计
  Map<String, int> getUserRoleStatistics() {
    final Map<String, int> statistics = {};

    for (final user in _users) {
      statistics[user.role] = (statistics[user.role] ?? 0) + 1;
    }

    return statistics;
  }

  // 根据ID查找用户
  UserModel? findUserById(int userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  // 禁用/启用用户
  Future<bool> toggleUserStatus(int userId, int status) async {
    try {
      // 这里需要实现相应的API调用
      // 暂时模拟更新
      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _users[index] = _users[index].copyWith(status: status);
        ToastUtils.showSuccess(status == 1 ? '用户已启用' : '用户已禁用');
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = '操作失败：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 计算总收入
  double getTotalRevenue() {
    return _revenueStats.fold(0.0, (sum, stat) => sum + stat.revenue);
  }

  // 计算总订单数
  int getTotalOrders() {
    return _revenueStats.fold(0, (sum, stat) => sum + stat.ordersCount);
  }

  // 计算平均订单金额
  double getAverageOrderAmount() {
    final totalOrders = getTotalOrders();
    if (totalOrders == 0) return 0.0;
    return getTotalRevenue() / totalOrders;
  }

  // 获取销量最高的菜品
  SalesRankingModel? getTopSellingDish() {
    if (_salesRanking.isEmpty) return null;
    return _salesRanking.reduce(
      (a, b) => a.totalQuantity > b.totalQuantity ? a : b,
    );
  }

  // 获取收入最高的菜品
  SalesRankingModel? getTopRevenueDish() {
    if (_salesRanking.isEmpty) return null;
    return _salesRanking.reduce(
      (a, b) => a.totalAmount > b.totalAmount ? a : b,
    );
  }

  // 获取日期范围内的统计
  List<StatisticsModel> getStatsByDateRange(String startDate, String endDate) {
    return _revenueStats.where((stat) {
      if (stat.date == null) return false;
      return stat.date!.compareTo(startDate) >= 0 &&
          stat.date!.compareTo(endDate) <= 0;
    }).toList();
  }

  // 检查用户是否可以修改角色
  bool canModifyUserRole(int userId) {
    final currentUser = AuthService.getCurrentUserId();
    // 不能修改自己的角色
    return userId != currentUser;
  }

  // 获取活跃用户（最近登录的用户）
  List<UserModel> getActiveUsers({int days = 7}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _users.where((user) {
      if (user.lastLoginTime == null) return false;
      final lastLogin = DateTime.tryParse(user.lastLoginTime!);
      return lastLogin != null && lastLogin.isAfter(cutoffDate);
    }).toList();
  }

  // 获取新用户（最近注册的用户）
  List<UserModel> getNewUsers({int days = 7}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return _users.where((user) {
      if (user.createTime == null) return false;
      final createTime = DateTime.tryParse(user.createTime!);
      return createTime != null && createTime.isAfter(cutoffDate);
    }).toList();
  }

  // 搜索用户
  List<UserModel> searchUsers(String keyword) {
    if (keyword.isEmpty) return _users;

    final lowerKeyword = keyword.toLowerCase();
    return _users
        .where(
          (user) =>
              user.username.toLowerCase().contains(lowerKeyword) ||
              (user.phone != null && user.phone!.contains(keyword)) ||
              (user.email != null &&
                  user.email!.toLowerCase().contains(lowerKeyword)),
        )
        .toList();
  }

  // 验证角色数据
  String? validateRoleChange(String role, UserModel currentUser) {
    final validRoles = ['customer', 'merchant', 'admin'];

    if (!validRoles.contains(role)) {
      return '无效的用户角色';
    }

    // 如果是管理员，确保至少有一个管理员存在
    if (currentUser.role == 'admin' && role != 'admin') {
      final adminCount = _users.where((user) => user.role == 'admin').length;
      if (adminCount <= 1) {
        return '至少需要保留一个管理员账户';
      }
    }

    return null; // 验证通过
  }

  // 清空统计数据
  void clearStats() {
    _revenueStats.clear();
    _salesRanking.clear();
  }

  // 切换菜品状态（上架/下架）
  Future<bool> toggleDishStatus(int dishId, int status) async {
    try {
      final response = await ApiService.updateDishStatus(dishId, status);
      if (response.data['ok'] == true) {
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '操作失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // 删除菜品
  Future<bool> deleteDish(int dishId) async {
    try {
      final response = await ApiService.deleteDish(dishId);
      if (response.data['ok'] == true) {
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '删除失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    }
  }

  // ============= 订单管理 =============

  // 获取所有订单列表
  Future<bool> loadOrders({
    bool refresh = false,
    int page = 1,
    int limit = 20,
    String? status,
    int? userId,
    int? merchantId,
    int? shopId,
  }) async {
    if (_isLoadingOrders) return false;

    try {
      _isLoadingOrders = true;
      _errorMessage = null;

      if (refresh) {
        _currentPage = 1;
        _orders.clear();
      }

      final response = await ApiService.getAllOrders(
        page: page,
        limit: limit,
        status: status,
        userId: userId,
        merchantId: merchantId,
        shopId: shopId,
      );

      if (response.data['ok'] == true) {
        final List<dynamic> ordersData = response.data['data'] ?? [];
        _totalOrders = response.data['total'] ?? 0;
        _orders = ordersData.map((json) => OrderModel.fromJson(json)).toList();
        _currentPage = page;

        notifyListeners();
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
      _isLoadingOrders = false;
    }
  }

  // 更新订单状态
  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      final response = await ApiService.updateOrderStatus(orderId, status);
      if (response.data['ok'] == true) {
        // 更新本地订单状态
        final index = _orders.indexWhere((order) => order.id == orderId);
        if (index != -1) {
          _orders[index] = _orders[index].copyWith(status: status);
          notifyListeners();
        }
        ToastUtils.showSuccess('订单状态更新成功');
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

  // 刷新订单列表
  Future<bool> refreshOrders({
    String? status,
    int? userId,
    int? merchantId,
    int? shopId,
  }) async {
    return await loadOrders(
      refresh: true,
      status: status,
      userId: userId,
      merchantId: merchantId,
      shopId: shopId,
    );
  }

  // 释放资源
  @override
  void dispose() {
    _users.clear();
    _revenueStats.clear();
    _salesRanking.clear();
    super.dispose();
  }
}
