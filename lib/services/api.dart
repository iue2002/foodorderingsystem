import 'package:dio/dio.dart';

class ApiService {
  // NOTE: adjust baseUrl for device/emulator: use 10.0.2.2 for Android emulator
  static final Dio dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000'));

  static Future<Response> getDishes({
    int page = 1,
    int limit = 20,
    String kw = '',
  }) {
    return dio.get(
      '/api/dishes',
      queryParameters: {'page': page, 'limit': limit, 'kw': kw},
    );
  }

  static Future<Response> login(String username, String password) {
    return dio.post(
      '/api/auth/login',
      data: {'username': username, 'password': password},
    );
  }

  static Future<Response> register(
    String username,
    String password,
    String phone,
  ) {
    return dio.post(
      '/api/auth/register',
      data: {'username': username, 'password': password, 'phone': phone},
    );
  }

  static Future<Response> createOrder(
    String token,
    Map<String, dynamic> payload,
  ) {
    return dio.post(
      '/api/orders',
      data: payload,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
