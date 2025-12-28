import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final int id;
  final String username;
  final String? phone;
  final String? email;
  final String? avatar;
  final int? status;
  final String? lastLoginTime;
  final String role;
  final String? createTime;

  // 商家专用字段
  final String? shopName;
  final String? shopAvatar;
  final String? shopDescription;
  final int? categoryId;
  final int? shopStatus;

  const UserModel({
    required this.id,
    required this.username,
    this.phone,
    this.email,
    this.avatar,
    this.status,
    this.lastLoginTime,
    required this.role,
    required this.createTime,
    this.shopName,
    this.shopAvatar,
    this.shopDescription,
    this.categoryId,
    this.shopStatus,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // 处理status字段的类型转换
    int? statusInt;
    final status = json['status'];
    if (status != null) {
      if (status is int) {
        statusInt = status;
      } else if (status is String) {
        switch (status) {
          case 'active':
            statusInt = 1;
            break;
          case 'locked':
          case 'inactive':
            statusInt = 0;
            break;
          case 'pending':
            statusInt = 2;
            break;
          default:
            statusInt = null;
        }
      }
    }

    // 处理createTime字段
    String? createTimeStr;
    final createTime = json['create_time'];
    if (createTime != null) {
      if (createTime is String) {
        createTimeStr = createTime;
      } else if (createTime is DateTime) {
        createTimeStr = createTime.toIso8601String();
      }
    }

    // 处理lastLoginTime字段
    String? lastLoginTimeStr;
    final lastLoginTime = json['last_login_time'];
    if (lastLoginTime != null) {
      if (lastLoginTime is String) {
        lastLoginTimeStr = lastLoginTime;
      } else if (lastLoginTime is DateTime) {
        lastLoginTimeStr = lastLoginTime.toIso8601String();
      }
    }

    final map = Map<String, dynamic>.from(json);
    map['status'] = statusInt;
    map['createTime'] = createTimeStr;
    map['lastLoginTime'] = lastLoginTimeStr;

    return _$UserModelFromJson(map);
  }
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  bool get isActive => status == 1;
  bool get isMerchant => role == 'merchant';
  bool get isAdmin => role == 'admin';
  bool get isCustomer => role == 'customer';

  UserModel copyWith({
    int? id,
    String? username,
    String? phone,
    String? email,
    String? avatar,
    int? status,
    String? lastLoginTime,
    String? role,
    String? createTime,
    String? shopName,
    String? shopAvatar,
    String? shopDescription,
    int? categoryId,
    int? shopStatus,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      status: status ?? this.status,
      lastLoginTime: lastLoginTime ?? this.lastLoginTime,
      role: role ?? this.role,
      createTime: createTime ?? this.createTime,
      shopName: shopName ?? this.shopName,
      shopAvatar: shopAvatar ?? this.shopAvatar,
      shopDescription: shopDescription ?? this.shopDescription,
      categoryId: categoryId ?? this.categoryId,
      shopStatus: shopStatus ?? this.shopStatus,
    );
  }
}
