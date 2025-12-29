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
      shopId: $checkedConvert('shop_id', (v) => (v as num?)?.toInt()),
      merchantId: $checkedConvert('merchant_id', (v) => (v as num?)?.toInt()),
      totalPrice: $checkedConvert('total_price', (v) => v as String),
      status: $checkedConvert('status', (v) => v as String),
      addressId: $checkedConvert('address_id', (v) => (v as num?)?.toInt()),
      payType: $checkedConvert('pay_type', (v) => v as String? ?? 'wechat'),
      payTime: $checkedConvert('pay_time', (v) => v as String?),
      cancelReason: $checkedConvert('cancel_reason', (v) => v as String?),
      cancelBy: $checkedConvert('cancel_by', (v) => v as String?),
      remark: $checkedConvert('remark', (v) => v as String?),
      createTime: $checkedConvert('create_time', (v) => v as String),
      items: $checkedConvert(
        'items',
        (v) => (v as List<dynamic>)
            .map((e) => OrderDetailModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      userName: $checkedConvert('user_name', (v) => v as String?),
      shopName: $checkedConvert('shop_name', (v) => v as String?),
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
    'shopId': 'shop_id',
    'merchantId': 'merchant_id',
    'totalPrice': 'total_price',
    'addressId': 'address_id',
    'payType': 'pay_type',
    'payTime': 'pay_time',
    'cancelReason': 'cancel_reason',
    'cancelBy': 'cancel_by',
    'createTime': 'create_time',
    'userName': 'user_name',
    'shopName': 'shop_name',
  },
);

Map<String, dynamic> _$OrderModelToJson(OrderModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'shop_id': instance.shopId,
      'merchant_id': instance.merchantId,
      'total_price': instance.totalPrice,
      'status': instance.status,
      'address_id': instance.addressId,
      'pay_type': instance.payType,
      'pay_time': instance.payTime,
      'cancel_reason': instance.cancelReason,
      'cancel_by': instance.cancelBy,
      'remark': instance.remark,
      'create_time': instance.createTime,
      'items': instance.items,
      'user_name': instance.userName,
      'shop_name': instance.shopName,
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
