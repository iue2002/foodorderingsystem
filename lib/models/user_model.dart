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
  final String createTime;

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

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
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
