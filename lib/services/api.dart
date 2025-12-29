import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
// removed unused model imports to satisfy analyzer

class ApiService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  // 根据平台选择合适的 baseUrl
  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    }
    // 真机调试：使用电脑的局域网IP
    // 注意：手机和电脑需要在同一个网络（如手机热点或WiFi）
    return 'http://192.168.1.11:3000/api';
  }

  // 公开的 baseUrl getter，供其他服务使用
  static String get baseUrl => _baseUrl;

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // 添加拦截器处理认证
  static void setupInterceptors() {
    // 请求拦截器 - 添加认证头
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorage.read(key: 'auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) {
          // 处理401错误，跳转到登录页
          if (error.response?.statusCode == 401) {
            // 这里可以触发登出逻辑
            _secureStorage.delete(key: 'auth_token');
          }
          handler.next(error);
        },
      ),
    );
  }

  // 通用请求方法
  static Future<Response> _safeRequest(
    Future<Response> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      // 如果是后端返回非 2xx 的响应，直接返回该 Response，让上层处理后端返回的 message
      if (e.type == DioExceptionType.badResponse && e.response != null) {
        return e.response!;
      }
      throw _handleDioError(e);
    }
  }

  static String _handleDioError(DioException e) {
    debugPrint('DioException type: ${e.type}');
    debugPrint('DioException message: ${e.message}');
    debugPrint('DioException response: ${e.response}');

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return '请求超时，请检查网络连接';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? '请求失败';
        return 'HTTP $statusCode: $message';
      case DioExceptionType.cancel:
        return '请求已取消';
      case DioExceptionType.unknown:
        return '网络连接异常，请检查网络设置';
      default:
        return '未知错误：${e.message}';
    }
  }

  // ============= 认证相关 =============

  static Future<Response> login(String username, String password) async {
    return _safeRequest(
      () => dio.post(
        '/auth/login',
        data: {'username': username, 'password': password},
      ),
    );
  }

  static Future<Response> register({
    required String username,
    required String password,
    required String phone,
    String? email,
    String? role = 'customer',
    String? shopName,
    String? shopDescription,
    String? shopImage,
    int? categoryId,
  }) async {
    return _safeRequest(
      () => dio.post(
        '/auth/register',
        data: {
          'username': username,
          'password': password,
          'phone': phone,
          if (email != null) 'email': email,
          'role': role,
          if (shopName != null) 'shopName': shopName,
          if (shopDescription != null) 'shopDescription': shopDescription,
          if (shopImage != null) 'shopImage': shopImage,
          if (categoryId != null) 'categoryId': categoryId,
        },
      ),
    );
  }

  static Future<Response> getCurrentUser() async {
    return _safeRequest(() => dio.get('/auth/me'));
  }

  static Future<Response> updateCurrentUser(Map<String, dynamic> data) async {
    return _safeRequest(() => dio.put('/auth/me', data: data));
  }

  // ============= 分类相关 =============

  static Future<Response> getCategories() async {
    return _safeRequest(() => dio.get('/categories'));
  }

  // ============= 菜品相关 =============

  static Future<Response> getDishes({
    int page = 1,
    int limit = 20,
    String kw = '',
    int? categoryId,
  }) async {
    return _safeRequest(
      () => dio.get(
        '/dishes',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (kw.isNotEmpty) 'kw': kw,
          if (categoryId != null) 'category_id': categoryId,
        },
      ),
    );
  }

  static Future<Response> getDishDetail(int dishId) async {
    return _safeRequest(() => dio.get('/dishes/$dishId'));
  }

  static Future<Response> createDish(Map<String, dynamic> dishData) async {
    return _safeRequest(() => dio.post('/dishes', data: dishData));
  }

  static Future<Response> updateDish(
    int dishId,
    Map<String, dynamic> dishData,
  ) async {
    return _safeRequest(() => dio.put('/dishes/$dishId', data: dishData));
  }

  static Future<Response> deleteDish(int dishId) async {
    return _safeRequest(() => dio.delete('/dishes/$dishId'));
  }

  // ============= Merchant: 商家专用接口 =============
  static Future<Response> getMerchantDishes({
    String? kw,
    int? categoryId,
    String? sortBy,
    String? sortOrder,
  }) async {
    return _safeRequest(
      () => dio.get(
        '/merchant/dishes',
        queryParameters: {
          if (kw != null && kw.isNotEmpty) 'kw': kw,
          if (categoryId != null) 'categoryId': categoryId,
          if (sortBy != null) 'sortBy': sortBy,
          if (sortOrder != null) 'sortOrder': sortOrder,
        },
      ),
    );
  }

  static Future<Response> createMerchantDish(
    Map<String, dynamic> dishData,
  ) async {
    return _safeRequest(() => dio.post('/merchant/dishes', data: dishData));
  }

  static Future<Response> updateMerchantDish(
    int dishId,
    Map<String, dynamic> dishData,
  ) async {
    return _safeRequest(
      () => dio.put('/merchant/dishes/$dishId', data: dishData),
    );
  }

  static Future<Response> deleteMerchantDish(int dishId) async {
    return _safeRequest(() => dio.delete('/merchant/dishes/$dishId'));
  }

  static Future<Response> getMerchantOrders({String? status}) async {
    return _safeRequest(
      () => dio.get(
        '/merchant/orders',
        queryParameters: {if (status != null) 'status': status},
      ),
    );
  }

  static Future<Response> getMerchantShop() async {
    return _safeRequest(() => dio.get('/merchant/shop'));
  }

  static Future<Response> updateMerchantShop(Map<String, dynamic> data) async {
    return _safeRequest(() => dio.put('/merchant/shop', data: data));
  }

  static Future<Response> toggleMerchantShopStatus(String status) async {
    return _safeRequest(
      () => dio.put('/merchant/shop/status', data: {'status': status}),
    );
  }

  static Future<Response> uploadMerchantImageBase64(String imageBase64) async {
    return _safeRequest(
      () => dio.post(
        '/merchant/shop/upload-base64',
        data: {'imageBase64': imageBase64},
      ),
    );
  }

  static Future<Response> getMerchantMe() async {
    return _safeRequest(() => dio.get('/merchant/me'));
  }

  static Future<Response> updateMerchantMe(Map<String, dynamic> data) async {
    return _safeRequest(() => dio.put('/merchant/me', data: data));
  }

  static Future<Response> changeMerchantPassword(
    String oldPassword,
    String newPassword,
  ) async {
    return _safeRequest(
      () => dio.post(
        '/merchant/change-password',
        data: {'oldPassword': oldPassword, 'newPassword': newPassword},
      ),
    );
  }

  static Future<Response> updateMerchantOrderStatus(
    int orderId,
    String status,
  ) async {
    return _safeRequest(
      () =>
          dio.put('/merchant/orders/$orderId/status', data: {'status': status}),
    );
  }

  static Future<Response> updateDishStatus(int dishId, int status) async {
    return _safeRequest(
      () => dio.put('/admin/dishes/$dishId/status', data: {'status': status}),
    );
  }

  // ============= 优惠券相关 =============

  static Future<Response> getCoupons() async {
    return _safeRequest(() => dio.get('/coupons'));
  }

  static Future<Response> validateCoupon(String code, double amount) async {
    return _safeRequest(
      () =>
          dio.post('/coupons/validate', data: {'code': code, 'amount': amount}),
    );
  }

  static Future<Response> createCoupon(Map<String, dynamic> couponData) async {
    return _safeRequest(() => dio.post('/coupons', data: couponData));
  }

  static Future<Response> deleteCoupon(int couponId) async {
    return _safeRequest(() => dio.delete('/coupons/$couponId'));
  }

  // ============= 订单相关 =============

  static Future<Response> createOrder({
    required List<Map<String, dynamic>> items,
    String? couponCode,
    int? addressId,
    String? payType,
    String? remark,
  }) async {
    return _safeRequest(
      () => dio.post(
        '/orders',
        data: {
          'items': items,
          if (couponCode != null) 'couponCode': couponCode,
          if (addressId != null) 'addressId': addressId,
          if (payType != null) 'payType': payType,
          if (remark != null) 'remark': remark,
        },
      ),
    );
  }

  static Future<Response> payOrder(int orderId) async {
    return _safeRequest(() => dio.put('/orders/$orderId/pay'));
  }

  static Future<Response> cancelOrder(
    int orderId, {
    String? cancelBy,
    String? cancelReason,
  }) async {
    return _safeRequest(
      () => dio.put(
        '/orders/$orderId/cancel',
        data: {
          if (cancelBy != null) 'cancelBy': cancelBy,
          if (cancelReason != null) 'cancelReason': cancelReason,
        },
      ),
    );
  }

  static Future<Response> completeOrder(int orderId) async {
    return _safeRequest(() => dio.put('/orders/$orderId/complete'));
  }

  static Future<Response> getOrderDetail(int orderId) async {
    return _safeRequest(() => dio.get('/orders/$orderId'));
  }

  static Future<Response> getUserOrders(
    int userId, {
    int page = 1,
    int limit = 20,
  }) async {
    return _safeRequest(
      () => dio.get(
        '/orders/user/$userId',
        queryParameters: {'page': page, 'limit': limit},
      ),
    );
  }

  // ============= Admin: 用户管理相关 =============
  static Future<Response> getUserDetail(int userId) async {
    return _safeRequest(() => dio.get('/admin/users/$userId'));
  }

  static Future<Response> updateUser(
    int userId,
    Map<String, dynamic> data,
  ) async {
    return _safeRequest(() => dio.put('/admin/users/$userId', data: data));
  }

  static Future<Response> deleteUser(int userId) async {
    return _safeRequest(() => dio.delete('/admin/users/$userId'));
  }

  static Future<Response> refundOrder(
    int userId,
    int orderId, {
    String? reason,
  }) async {
    return _safeRequest(
      () => dio.post(
        '/admin/users/$userId/refund',
        data: {'orderId': orderId, if (reason != null) 'reason': reason},
      ),
    );
  }

  static Future<Response> changeUserPassword(
    int userId,
    String password,
  ) async {
    return _safeRequest(
      () => dio.post(
        '/admin/users/$userId/change_password',
        data: {'password': password},
      ),
    );
  }

  static Future<Response> getAllOrders({
    int page = 1,
    int limit = 20,
    String? status,
    int? userId,
    int? merchantId,
    int? shopId,
  }) async {
    return _safeRequest(
      () => dio.get(
        '/admin/orders',
        queryParameters: {
          'page': page,
          'limit': limit,
          if (status != null) 'status': status,
          if (userId != null) 'userId': userId,
          if (merchantId != null) 'merchantId': merchantId,
          if (shopId != null) 'shopId': shopId,
        },
      ),
    );
  }

  static Future<Response> updateOrderStatus(int orderId, String status) async {
    return _safeRequest(
      () => dio.put('/admin/orders/$orderId/status', data: {'status': status}),
    );
  }

  // ============= 地址相关 =============

  static Future<Response> getAddress(int userId) async {
    return _safeRequest(() => dio.get('/addresses/user/$userId'));
  }

  static Future<Response> createAddress(
    Map<String, dynamic> addressData,
  ) async {
    return _safeRequest(() => dio.post('/addresses', data: addressData));
  }

  static Future<Response> updateAddress(
    int addressId,
    Map<String, dynamic> addressData,
  ) async {
    return _safeRequest(
      () => dio.put('/addresses/$addressId', data: addressData),
    );
  }

  static Future<Response> deleteAddress(int addressId) async {
    return _safeRequest(() => dio.delete('/addresses/$addressId'));
  }

  // ============= 评价相关 =============

  static Future<Response> getDishReviews(int dishId) async {
    return _safeRequest(() => dio.get('/reviews/dish/$dishId'));
  }

  static Future<Response> getOrderReviews(int orderId) async {
    return _safeRequest(() => dio.get('/reviews/order/$orderId'));
  }

  static Future<Response> createReview(Map<String, dynamic> reviewData) async {
    return _safeRequest(() => dio.post('/reviews', data: reviewData));
  }

  static Future<Response> getAllReviews({int page = 1, int limit = 20}) async {
    return _safeRequest(
      () =>
          dio.get('/reviews', queryParameters: {'page': page, 'limit': limit}),
    );
  }

  static Future<Response> deleteReview(int reviewId) async {
    return _safeRequest(() => dio.delete('/reviews/$reviewId'));
  }

  // ============= 用户管理相关 =============

  static Future<Response> getUsers({int page = 1, int limit = 20}) async {
    return _safeRequest(
      () => dio.get(
        '/admin/users',
        queryParameters: {'page': page, 'limit': limit},
      ),
    );
  }

  static Future<Response> updateUserRole(int userId, String role) async {
    return _safeRequest(
      () => dio.put('/admin/users/$userId/role', data: {'role': role}),
    );
  }

  // ============= 统计相关 =============

  static Future<Response> getSalesStats({
    String? from,
    String? to,
    int top = 10,
  }) async {
    return _safeRequest(
      () => dio.get(
        '/admin/stats/sales',
        queryParameters: {
          if (from != null) 'from': from,
          if (to != null) 'to': to,
          'top': top,
        },
      ),
    );
  }

  static Future<Response> getRevenueStats({String? from, String? to}) async {
    return _safeRequest(
      () => dio.get(
        '/admin/stats/revenue',
        queryParameters: {
          if (from != null) 'from': from,
          if (to != null) 'to': to,
        },
      ),
    );
  }

  // ============= 管理：商家申请审核相关 =============
  static Future<Response> getPendingMerchants() async {
    return _safeRequest(() => dio.get('/admin/merchants/pending'));
  }

  static Future<Response> approveMerchant(int userId) async {
    return _safeRequest(() => dio.post('/admin/merchants/$userId/approve'));
  }

  static Future<Response> rejectMerchant(int userId, {String? reason}) async {
    return _safeRequest(
      () => dio.post(
        '/admin/merchants/$userId/reject',
        data: {if (reason != null) 'reason': reason},
      ),
    );
  }

  // ============= 健康检查 =============

  static Future<Response> healthCheck() async {
    return _safeRequest(() => dio.get('/health'));
  }
}
