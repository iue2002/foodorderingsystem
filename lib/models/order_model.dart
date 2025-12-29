import 'package:json_annotation/json_annotation.dart';
import 'dish_model.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderModel {
  final int id;
  final int userId;
  final int? shopId;
  final int? merchantId;
  final String totalPrice;
  final String status;
  final int? addressId;
  final String payType;
  final String? payTime;
  final String? cancelReason;
  final String? cancelBy;
  final String? remark;
  final String createTime;
  final List<OrderDetailModel> items;

  // 扩展字段
  final String? userName;
  final String? shopName;
  final AddressModel? address;

  const OrderModel({
    required this.id,
    required this.userId,
    this.shopId,
    this.merchantId,
    required this.totalPrice,
    required this.status,
    this.addressId,
    this.payType = 'wechat',
    this.payTime,
    this.cancelReason,
    this.cancelBy,
    this.remark,
    required this.createTime,
    required this.items,
    this.userName,
    this.shopName,
    this.address,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // 处理嵌套的 user 对象
    String? userName = json['user_name'] as String?;

    // 如果顶层没有 user_name，尝试从 user 对象中获取
    if (userName == null && json['user'] is Map) {
      final user = json['user'] as Map<String, dynamic>;
      userName = user['username'] as String?;
    }

    // 处理嵌套的 shop 对象
    String? shopName = json['shop_name'] as String?;

    // 如果顶层没有 shop_name，尝试从 shop 对象中获取
    if (shopName == null && json['shop'] is Map) {
      final shop = json['shop'] as Map<String, dynamic>;
      shopName = shop['name'] as String?;
    }

    return _$OrderModelFromJson({
      ...json,
      'userName': userName,
      'shopName': shopName,
    });
  }
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  double get totalPriceValue => double.tryParse(totalPrice) ?? 0.0;
  String get formattedTotalPrice => '¥${totalPriceValue.toStringAsFixed(2)}';

  OrderStatus get orderStatus {
    switch (status) {
      case 'pending':
        return OrderStatus.pending;
      case 'delivering':
        return OrderStatus.delivering;
      case 'delivered':
        return OrderStatus.delivered;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pending;
    }
  }

  String get statusText {
    switch (orderStatus) {
      case OrderStatus.pending:
        return '待支付';
      case OrderStatus.delivering:
        return '待配送';
      case OrderStatus.delivered:
        return '配送中';
      case OrderStatus.completed:
        return '完成';
      case OrderStatus.cancelled:
        return '已取消';
    }
  }

  String get cancelByText {
    if (cancelBy == 'customer') return '消费者';
    if (cancelBy == 'merchant') return '商家';
    return '未知';
  }

  OrderModel copyWith({
    int? id,
    int? userId,
    int? shopId,
    int? merchantId,
    String? totalPrice,
    String? status,
    int? addressId,
    String? payType,
    String? payTime,
    String? remark,
    String? createTime,
    List<OrderDetailModel>? items,
    String? userName,
    String? shopName,
    AddressModel? address,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      shopId: shopId ?? this.shopId,
      merchantId: merchantId ?? this.merchantId,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      addressId: addressId ?? this.addressId,
      payType: payType ?? this.payType,
      payTime: payTime ?? this.payTime,
      remark: remark ?? this.remark,
      createTime: createTime ?? this.createTime,
      items: items ?? this.items,
      userName: userName ?? this.userName,
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
    );
  }
}

enum OrderStatus {
  pending,    // 待支付
  delivering, // 待配送
  delivered,  // 配送中
  completed,  // 完成
  cancelled,  // 已取消
}

@JsonSerializable()
class OrderDetailModel {
  final int id;
  final int orderId;
  final int dishId;
  final int quantity;
  final String price;
  final DishModel? dish;

  const OrderDetailModel({
    required this.id,
    required this.orderId,
    required this.dishId,
    required this.quantity,
    required this.price,
    this.dish,
  });

  factory OrderDetailModel.fromJson(Map<String, dynamic> json) => _$OrderDetailModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderDetailModelToJson(this);

  double get priceValue => double.tryParse(price) ?? 0.0;
  double get totalPrice => priceValue * quantity;
  
  String get formattedPrice => '¥${priceValue.toStringAsFixed(2)}';
  String get formattedTotalPrice => '¥${totalPrice.toStringAsFixed(2)}';
}

@JsonSerializable()
class AddressModel {
  final int id;
  final int userId;
  final String consignee;
  final String phone;
  final String detail;
  final int isDefault;

  const AddressModel({
    required this.id,
    required this.userId,
    required this.consignee,
    required this.phone,
    required this.detail,
    required this.isDefault,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) => _$AddressModelFromJson(json);
  Map<String, dynamic> toJson() => _$AddressModelToJson(this);

  bool get isDefaultAddress => isDefault == 1;
  
  String get fullAddress => '$detail ($consignee $phone)';
}