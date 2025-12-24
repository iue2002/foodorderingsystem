// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderModel _$OrderModelFromJson(Map<String, dynamic> json) => $checkedCreate(
  'OrderModel',
  json,
  ($checkedConvert) {
    final val = OrderModel(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      userId: $checkedConvert('user_id', (v) => (v as num).toInt()),
      totalPrice: $checkedConvert('total_price', (v) => v as String),
      couponId: $checkedConvert('coupon_id', (v) => (v as num?)?.toInt()),
      discountAmount: $checkedConvert('discount_amount', (v) => v as String?),
      status: $checkedConvert('status', (v) => v as String),
      createTime: $checkedConvert('create_time', (v) => v as String),
      items: $checkedConvert(
        'items',
        (v) => (v as List<dynamic>)
            .map((e) => OrderDetailModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      userName: $checkedConvert('user_name', (v) => v as String?),
      couponCode: $checkedConvert('coupon_code', (v) => v as String?),
      address: $checkedConvert(
        'address',
        (v) =>
            v == null ? null : AddressModel.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'userId': 'user_id',
    'totalPrice': 'total_price',
    'couponId': 'coupon_id',
    'discountAmount': 'discount_amount',
    'createTime': 'create_time',
    'userName': 'user_name',
    'couponCode': 'coupon_code',
  },
);

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'total_price': instance.totalPrice,
      'coupon_id': instance.couponId,
      'discount_amount': instance.discountAmount,
      'status': instance.status,
      'create_time': instance.createTime,
      'items': instance.items,
      'user_name': instance.userName,
      'coupon_code': instance.couponCode,
      'address': instance.address,
    };

OrderDetailModel _$OrderDetailModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'OrderDetailModel',
      json,
      ($checkedConvert) {
        final val = OrderDetailModel(
          id: $checkedConvert('id', (v) => (v as num).toInt()),
          orderId: $checkedConvert('order_id', (v) => (v as num).toInt()),
          dishId: $checkedConvert('dish_id', (v) => (v as num).toInt()),
          quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
          price: $checkedConvert('price', (v) => v as String),
          dish: $checkedConvert(
            'dish',
            (v) => v == null
                ? null
                : DishModel.fromJson(v as Map<String, dynamic>),
          ),
        );
        return val;
      },
      fieldKeyMap: const {'orderId': 'order_id', 'dishId': 'dish_id'},
    );

Map<String, dynamic> _$OrderDetailModelToJson(OrderDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_id': instance.orderId,
      'dish_id': instance.dishId,
      'quantity': instance.quantity,
      'price': instance.price,
      'dish': instance.dish,
    };

AddressModel _$AddressModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'AddressModel',
      json,
      ($checkedConvert) {
        final val = AddressModel(
          id: $checkedConvert('id', (v) => (v as num).toInt()),
          userId: $checkedConvert('user_id', (v) => (v as num).toInt()),
          consignee: $checkedConvert('consignee', (v) => v as String),
          phone: $checkedConvert('phone', (v) => v as String),
          detail: $checkedConvert('detail', (v) => v as String),
          isDefault: $checkedConvert('is_default', (v) => (v as num).toInt()),
        );
        return val;
      },
      fieldKeyMap: const {'userId': 'user_id', 'isDefault': 'is_default'},
    );

Map<String, dynamic> _$AddressModelToJson(AddressModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'consignee': instance.consignee,
      'phone': instance.phone,
      'detail': instance.detail,
      'is_default': instance.isDefault,
    };
