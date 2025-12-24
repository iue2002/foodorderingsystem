import 'package:json_annotation/json_annotation.dart';
import 'dish_model.dart';

part 'order_model.g.dart';

@JsonSerializable()
class OrderModel {
  final int id;
  final int userId;
  final String totalPrice;
  final int? couponId;
  final String? discountAmount;
  final String status;
  final String createTime;
  final List<OrderDetailModel> items;
  
  // 扩展字段
  final String? userName;
  final String? couponCode;
  final AddressModel? address;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.totalPrice,
    this.couponId,
    this.discountAmount,
    required this.status,
    required this.createTime,
    required this.items,
    this.userName,
    this.couponCode,
    this.address,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);
  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  double get totalPriceValue => double.tryParse(totalPrice) ?? 0.0;
  double get discountAmountValue => double.tryParse(discountAmount ?? '0') ?? 0.0;
  double get finalPrice => totalPriceValue - discountAmountValue;
  
  String get formattedTotalPrice => '¥${totalPriceValue.toStringAsFixed(2)}';
  String get formattedFinalPrice => '¥${finalPrice.toStringAsFixed(2)}';

  OrderStatus get orderStatus {
    switch (status) {
      case 'pending':
        return OrderStatus.pending;
      case 'paid':
        return OrderStatus.paid;
      case 'finished':
        return OrderStatus.finished;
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
      case OrderStatus.paid:
        return '已支付';
      case OrderStatus.finished:
        return '已完成';
      case OrderStatus.cancelled:
        return '已取消';
    }
  }

  OrderModel copyWith({
    int? id,
    int? userId,
    String? totalPrice,
    int? couponId,
    String? discountAmount,
    String? status,
    String? createTime,
    List<OrderDetailModel>? items,
    String? userName,
    String? couponCode,
    AddressModel? address,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalPrice: totalPrice ?? this.totalPrice,
      couponId: couponId ?? this.couponId,
      discountAmount: discountAmount ?? this.discountAmount,
      status: status ?? this.status,
      createTime: createTime ?? this.createTime,
      items: items ?? this.items,
      userName: userName ?? this.userName,
      couponCode: couponCode ?? this.couponCode,
      address: address ?? this.address,
    );
  }
}

enum OrderStatus {
  pending,
  paid,
  finished,
  cancelled,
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