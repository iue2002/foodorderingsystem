import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_info';

  // 保存用户token
  static Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
  }

  // 获取用户token
  static Future<String?> getToken() async {
    return await _secureStorage.read(key: _tokenKey);
  }

  // 删除token
  static Future<void> removeToken() async {
    await _secureStorage.delete(key: _tokenKey);
  }

  // 保存用户信息
  static Future<void> saveUserInfo(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  // 获取用户信息
  static Future<UserModel?> getUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);

    if (userJson != null) {
      try {
        final Map<String, dynamic> userMap = jsonDecode(userJson);
        return UserModel.fromJson(userMap);
      } catch (e) {
        debugPrint('Error parsing user info: $e');
        return null;
      }
    }
    return null;
  }

  // 删除用户信息
  static Future<void> removeUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  // 完整登出
  static Future<void> logout() async {
    await Future.wait([removeToken(), removeUserInfo()]);
  }

  // 检查是否已登录
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final user = await getUserInfo();
    return token != null && user != null;
  }

  // 检查用户角色权限
  static Future<bool> hasRole(String role) async {
    final user = await getUserInfo();
    return user?.role == role;
  }

  // 检查是否为管理员
  static Future<bool> isAdmin() async {
    return await hasRole('admin');
  }

  // 检查是否为商家
  static Future<bool> isMerchant() async {
    return await hasRole('merchant');
  }

  // 检查是否为普通用户
  static Future<bool> isCustomer() async {
    return await hasRole('customer');
  }

  // 检查是否可以访问商家端
  static Future<bool> canAccessMerchant() async {
    final user = await getUserInfo();
    return user?.isMerchant == true || user?.isAdmin == true;
  }

  // 检查是否可以访问管理端
  static Future<bool> canAccessAdmin() async {
    final user = await getUserInfo();
    return user?.isAdmin == true;
  }

  // 解析JWT Token获取用户信息（不验证签名，仅用于获取基本信息）
  static Map<String, dynamic>? parseJWT(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));

      return jsonDecode(decoded);
    } catch (e) {
      debugPrint('Error parsing JWT: $e');
      return null;
    }
  }

  // 从Token获取用户ID
  static Future<int?> getCurrentUserId() async {
    final user = await getUserInfo();
    return user?.id;
  }

  // 刷新用户信息
  static Future<void> refreshUserInfo(UserModel newUser) async {
    await saveUserInfo(newUser);
  }
}
