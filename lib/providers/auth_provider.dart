import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api.dart';
import '../utils/toast_utils.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null && _token != null;

  // 角色权限检查
  bool get isAdmin => _user?.isAdmin == true;
  bool get isMerchant => _user?.isMerchant == true;
  bool get isCustomer => _user?.isCustomer == true;

  // 页面访问权限
  bool get canAccessMerchant => isMerchant || isAdmin;
  bool get canAccessAdmin => isAdmin;

  // 可选的初始 token（用于本地调试注入）
  AuthProvider({String? initialToken}) {
    if (initialToken != null) {
      _setLoading(true);
      try {
        _token = initialToken;
        final userData = AuthService.parseJWT(initialToken);
        if (userData != null) {
          _user = UserModel(
            id: userData['id'],
            username: userData['username'] ?? '',
            phone: userData['phone'],
            email: userData['email'],
            avatar: userData['avatar'],
            status: userData['status'] ?? 1,
            lastLoginTime: DateTime.now().toIso8601String(),
            role: userData['role'] ?? 'customer',
            createTime:
                userData['createTime'] ?? DateTime.now().toIso8601String(),
            shopName: userData['shopName'],
            shopAvatar: userData['shopAvatar'],
            shopDescription: userData['shopDescription'],
            categoryId: userData['categoryId'],
            shopStatus: userData['shopStatus'] ?? 1,
          );
          // 将 token 与用户信息保存到持久存储，模拟真实登录后的行为
          Future.microtask(() async {
            try {
              await AuthService.saveToken(initialToken);
              if (_user != null) await AuthService.saveUserInfo(_user!);
            } catch (_) {}
          });
        }
      } catch (e) {
        // ignore
      } finally {
        _setLoading(false);
      }
    } else {
      _initializeAuth();
    }
  }

  // 初始化认证状态
  Future<void> _initializeAuth() async {
    _setLoading(true);
    try {
      final token = await AuthService.getToken();
      final user = await AuthService.getUserInfo();

      if (token != null && user != null) {
        _token = token;
        _user = user;
      }
    } catch (e) {
      _setError('初始化认证状态失败: $e');
    } finally {
      _setLoading(false);
    }
  }

  // 登录
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.login(username, password);

      if (response.data['ok'] == true) {
        final token = response.data['token'];

        // 解析JWT token获取用户信息
        final userData = AuthService.parseJWT(token);
        if (userData != null) {
          final user = UserModel(
            id: userData['id'],
            username: userData['username'] ?? '',
            phone: userData['phone'],
            email: userData['email'],
            avatar: userData['avatar'],
            status: userData['status'] ?? 1,
            lastLoginTime: DateTime.now().toIso8601String(),
            role: userData['role'] ?? 'customer',
            createTime:
                userData['createTime'] ?? DateTime.now().toIso8601String(),
            shopName: userData['shopName'],
            shopAvatar: userData['shopAvatar'],
            shopDescription: userData['shopDescription'],
            categoryId: userData['categoryId'],
            shopStatus: userData['shopStatus'] ?? 1,
          );

          await AuthService.saveToken(token);
          await AuthService.saveUserInfo(user);

          _token = token;
          _user = user;

          notifyListeners();
          return true;
        } else {
          _setError('Token解析失败');
          return false;
        }
      } else {
        _setError(response.data['message'] ?? '登录失败');
        return false;
      }
    } catch (e) {
      _setError('登录失败: $e');
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 注册
  Future<bool> register({
    required String username,
    required String password,
    required String phone,
    String? email,
    String role = 'customer',
    // 商家注册专用字段
    String? shopName,
    String? shopAvatar,
    String? shopDescription,
    int? categoryId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await ApiService.register(
        username: username,
        password: password,
        phone: phone,
        email: email,
        role: role,
        shopName: shopName,
        shopDescription: shopDescription,
        shopImage: shopAvatar,
        categoryId: categoryId,
      );

      if (response.data['ok'] == true) {
        // 注册成功后自动登录
        return await login(username, password);
      } else {
        _setError(response.data['message'] ?? '注册失败');
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _setError('注册失败: $e');
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // 登出
  Future<void> logout() async {
    _setLoading(true);
    try {
      await AuthService.logout();
      _user = null;
      _token = null;
      _clearError();
      ToastUtils.showSuccess('已退出登录');
      notifyListeners();
    } catch (e) {
      _setError('登出失败: $e');
      ToastUtils.showError(_errorMessage!);
    } finally {
      _setLoading(false);
    }
  }

  // 更新用户信息
  Future<void> updateUserInfo(UserModel newUser) async {
    try {
      await AuthService.saveUserInfo(newUser);
      _user = newUser;
      notifyListeners();
    } catch (e) {
      _setError('更新用户信息失败: $e');
    }
  }

  // 更新头像
  Future<void> updateAvatar(String avatarUrl) async {
    if (_user == null) return;
    final updatedUser = UserModel(
      id: _user!.id,
      username: _user!.username,
      phone: _user!.phone,
      email: _user!.email,
      avatar: avatarUrl,
      status: _user!.status,
      lastLoginTime: _user!.lastLoginTime,
      role: _user!.role,
      createTime: _user!.createTime,
      shopName: _user!.shopName,
      shopAvatar: _user!.shopAvatar,
      shopDescription: _user!.shopDescription,
      categoryId: _user!.categoryId,
      shopStatus: _user!.shopStatus,
    );
    await updateUserInfo(updatedUser);
  }

  // 检查资源所有权
  bool canAccessResource(int resourceUserId) {
    if (isAdmin) return true;
    return _user?.id == resourceUserId;
  }

  // 检查商家权限（只能管理自己的店铺）
  bool canManageShop(int shopUserId) {
    if (isAdmin) return true;
    return isMerchant && _user?.id == shopUserId;
  }

  // 私有方法
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
