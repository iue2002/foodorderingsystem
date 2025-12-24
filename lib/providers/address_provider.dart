import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/api.dart';
import '../services/auth_service.dart';
import '../utils/toast_utils.dart';

class AddressModel {
  final int id;
  final int userId;
  final String consignee;
  final String phone;
  final String detail;
  final int isDefault;
  final String? createTime;

  AddressModel({
    required this.id,
    required this.userId,
    required this.consignee,
    required this.phone,
    required this.detail,
    required this.isDefault,
    this.createTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'consignee': consignee,
      'phone': phone,
      'detail': detail,
      'is_default': isDefault,
      'create_time': createTime,
    };
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'],
      userId: json['user_id'],
      consignee: json['consignee'],
      phone: json['phone'],
      detail: json['detail'],
      isDefault: json['is_default'] ?? 0,
      createTime: json['create_time'],
    );
  }

  AddressModel copyWith({
    int? id,
    int? userId,
    String? consignee,
    String? phone,
    String? detail,
    int? isDefault,
    String? createTime,
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      consignee: consignee ?? this.consignee,
      phone: phone ?? this.phone,
      detail: detail ?? this.detail,
      isDefault: isDefault ?? this.isDefault,
      createTime: createTime ?? this.createTime,
    );
  }

  bool get isDefaultAddress => isDefault == 1;

  String get fullAddress {
    return '$consignee $phone\n$detail';
  }
}

class AddressProvider with ChangeNotifier {
  List<AddressModel> _addresses = [];
  AddressModel? _defaultAddress;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  String? _errorMessage;

  // Getters
  List<AddressModel> get addresses => List.unmodifiable(_addresses);
  AddressModel? get defaultAddress => _defaultAddress;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;
  bool get hasError => _errorMessage != null;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _addresses.isEmpty;
  bool get isNotEmpty => _addresses.isNotEmpty;

  // 清除错误信息
  void clearError() {
    _errorMessage = null;
  }

  // 重置状态
  void resetState() {
    _addresses.clear();
    _defaultAddress = null;
    _errorMessage = null;
  }

  // 获取当前用户ID
  Future<int?> _getCurrentUserId() async {
    return await AuthService.getCurrentUserId();
  }

  // 加载用户地址列表
  Future<bool> loadAddresses() async {
    if (_isLoading) return false;

    try {
      _isLoading = true;
      _errorMessage = null;

      final userId = await _getCurrentUserId();
      if (userId == null) {
        _errorMessage = '用户未登录';
        return false;
      }

      final response = await ApiService.getAddress(userId);

      if (response.data['ok'] == true) {
        final List<dynamic> addressesData = response.data['data'] ?? [];
        _addresses = addressesData
            .map((json) => AddressModel.fromJson(json))
            .toList();

        // 设置默认地址
        _defaultAddress = _addresses.firstWhere(
          (address) => address.isDefaultAddress,
          orElse: () => _addresses.isNotEmpty
              ? _addresses.first
              : AddressModel(
                  id: 0,
                  userId: userId,
                  consignee: '',
                  phone: '',
                  detail: '',
                  isDefault: 0,
                ),
        );

        return true;
      } else {
        _errorMessage = response.data['message'] ?? '加载地址失败';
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

  // 创建新地址
  Future<bool> createAddress({
    required String consignee,
    required String phone,
    required String detail,
    bool isDefault = false,
  }) async {
    if (_isCreating) return false;

    try {
      _isCreating = true;
      _errorMessage = null;

      final response = await ApiService.createAddress({
        'consignee': consignee,
        'phone': phone,
        'detail': detail,
        'is_default': isDefault ? 1 : 0,
      });

      if (response.data['ok'] == true) {
        final newAddressId = response.data['id'];
        final userId = await _getCurrentUserId();

        final newAddress = AddressModel(
          id: newAddressId,
          userId: userId!,
          consignee: consignee,
          phone: phone,
          detail: detail,
          isDefault: isDefault ? 1 : 0,
          createTime: DateTime.now().toIso8601String(),
        );

        // 如果设置为默认地址，需要更新其他地址
        if (isDefault) {
          _addresses = _addresses
              .map((address) => address.copyWith(isDefault: 0))
              .toList();
          _defaultAddress = newAddress;
        }

        _addresses.insert(0, newAddress);

        ToastUtils.showSuccess('地址添加成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '添加地址失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isCreating = false;
    }
  }

  // 更新地址
  Future<bool> updateAddress({
    required int addressId,
    String? consignee,
    String? phone,
    String? detail,
    bool? isDefault,
  }) async {
    if (_isUpdating) return false;

    try {
      _isUpdating = true;
      _errorMessage = null;

      final Map<String, dynamic> updateData = {};
      if (consignee != null) updateData['consignee'] = consignee;
      if (phone != null) updateData['phone'] = phone;
      if (detail != null) updateData['detail'] = detail;
      if (isDefault != null) updateData['is_default'] = isDefault ? 1 : 0;

      final response = await ApiService.updateAddress(addressId, updateData);

      if (response.data['ok'] == true) {
        final index = _addresses.indexWhere(
          (address) => address.id == addressId,
        );
        if (index != -1) {
          final updatedAddress = _addresses[index].copyWith(
            consignee: consignee,
            phone: phone,
            detail: detail,
            isDefault: isDefault != null ? (isDefault ? 1 : 0) : null,
          );

          // 如果设置为默认地址，需要更新其他地址
          if (isDefault == true) {
            _addresses = _addresses
                .map(
                  (address) => address.id == addressId
                      ? address
                      : address.copyWith(isDefault: 0),
                )
                .toList();
            _defaultAddress = updatedAddress;
          } else {
            _addresses[index] = updatedAddress;
          }
        }

        ToastUtils.showSuccess('地址更新成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '更新地址失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isUpdating = false;
    }
  }

  // 删除地址
  Future<bool> deleteAddress(int addressId) async {
    if (_isDeleting) return false;

    try {
      _isDeleting = true;
      _errorMessage = null;

      final response = await ApiService.deleteAddress(addressId);

      if (response.data['ok'] == true) {
        _addresses.removeWhere((address) => address.id == addressId);

        // 如果删除的是默认地址，重新设置默认地址
        if (_defaultAddress?.id == addressId) {
          _defaultAddress =
              _addresses.isNotEmpty && _addresses.first.isDefaultAddress
              ? _addresses.first
              : (_addresses.isNotEmpty ? _addresses.first : null);
        }

        ToastUtils.showSuccess('地址删除成功');
        return true;
      } else {
        _errorMessage = response.data['message'] ?? '删除地址失败';
        ToastUtils.showError(_errorMessage!);
        return false;
      }
    } catch (e) {
      _errorMessage = '网络错误：$e';
      ToastUtils.showError(_errorMessage!);
      return false;
    } finally {
      _isDeleting = false;
    }
  }

  // 设置默认地址
  Future<bool> setDefaultAddress(int addressId) async {
    // 先将所有地址设为非默认
    for (final address in _addresses) {
      if (address.id != addressId && address.isDefaultAddress) {
        await updateAddress(addressId: address.id, isDefault: false);
      }
    }

    // 将指定地址设为默认
    return await updateAddress(addressId: addressId, isDefault: true);
  }

  // 根据ID查找地址
  AddressModel? findAddressById(int addressId) {
    try {
      return _addresses.firstWhere((address) => address.id == addressId);
    } catch (e) {
      return null;
    }
  }

  // 获取非默认地址列表
  List<AddressModel> getNonDefaultAddresses() {
    return _addresses.where((address) => !address.isDefaultAddress).toList();
  }

  // 验证手机号格式
  bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^1[3-9]\d{9}$');
    return phoneRegex.hasMatch(phone);
  }

  // 验证收货人姓名
  bool isValidConsignee(String consignee) {
    return consignee.trim().length >= 2 && consignee.trim().length <= 20;
  }

  // 验证详细地址
  bool isValidDetail(String detail) {
    return detail.trim().length >= 5 && detail.trim().length <= 200;
  }

  // 验证地址数据
  String? validateAddressData({
    required String consignee,
    required String phone,
    required String detail,
  }) {
    if (!isValidConsignee(consignee)) {
      return '收货人姓名长度应在2-20个字符之间';
    }

    if (!isValidPhone(phone)) {
      return '请输入正确的手机号码';
    }

    if (!isValidDetail(detail)) {
      return '详细地址长度应在5-200个字符之间';
    }

    return null; // 验证通过
  }

  // 格式化地址显示
  String formatAddressForDisplay(AddressModel address) {
    return '${address.consignee} ${address.phone}\n${address.detail}';
  }

  // 获取地址的简要显示
  String getShortAddress(AddressModel address) {
    final detail = address.detail;
    if (detail.length > 15) {
      return '${detail.substring(0, 15)}...';
    }
    return detail;
  }

  // 复制地址
  AddressModel copyAddress(AddressModel address) {
    return AddressModel(
      id: address.id,
      userId: address.userId,
      consignee: address.consignee,
      phone: address.phone,
      detail: address.detail,
      isDefault: address.isDefault,
      createTime: address.createTime,
    );
  }
}
