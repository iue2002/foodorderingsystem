// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => $checkedCreate(
  'UserModel',
  json,
  ($checkedConvert) {
    final val = UserModel(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      username: $checkedConvert('username', (v) => v as String),
      phone: $checkedConvert('phone', (v) => v as String?),
      email: $checkedConvert('email', (v) => v as String?),
      avatar: $checkedConvert('avatar', (v) => v as String?),
      status: $checkedConvert('status', (v) => (v as num?)?.toInt()),
      lastLoginTime: $checkedConvert('last_login_time', (v) => v as String?),
      role: $checkedConvert('role', (v) => v as String),
      createTime: $checkedConvert('create_time', (v) => v as String?),
      shopName: $checkedConvert('shop_name', (v) => v as String?),
      shopAvatar: $checkedConvert('shop_avatar', (v) => v as String?),
      shopDescription: $checkedConvert('shop_description', (v) => v as String?),
      categoryId: $checkedConvert('category_id', (v) => (v as num?)?.toInt()),
      shopStatus: $checkedConvert('shop_status', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'lastLoginTime': 'last_login_time',
    'createTime': 'create_time',
    'shopName': 'shop_name',
    'shopAvatar': 'shop_avatar',
    'shopDescription': 'shop_description',
    'categoryId': 'category_id',
    'shopStatus': 'shop_status',
  },
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'phone': instance.phone,
  'email': instance.email,
  'avatar': instance.avatar,
  'status': instance.status,
  'last_login_time': instance.lastLoginTime,
  'role': instance.role,
  'create_time': instance.createTime,
  'shop_name': instance.shopName,
  'shop_avatar': instance.shopAvatar,
  'shop_description': instance.shopDescription,
  'category_id': instance.categoryId,
  'shop_status': instance.shopStatus,
};
