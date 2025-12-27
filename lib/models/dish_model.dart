import 'package:json_annotation/json_annotation.dart';

part 'dish_model.g.dart';

// 随机图片URL（用于演示）
const _randomImageUrls = [
  'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&h=400&fit=crop',
  'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=400&h=400&fit=crop',
  'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=400&fit=crop',
  'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&h=400&fit=crop',
  'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=400&h=400&fit=crop',
];

// 默认菜品图片
const _defaultFoodImage =
    'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=400&fit=crop';

@JsonSerializable()
class DishModel {
  final int id;
  final String name;
  final String price;
  final String? image;
  final String? description;
  final int status;
  final int categoryId;
  final int stock;
  final int sales;
  final String? availableFrom;
  final String? availableTo;
  final String? createTime;

  // 分类信息
  final String? categoryName;

  // 店铺信息
  final String? shopName;
  final String? shopImage;

  const DishModel({
    required this.id,
    required this.name,
    required this.price,
    this.image,
    this.description,
    required this.status,
    required this.categoryId,
    required this.stock,
    required this.sales,
    this.availableFrom,
    this.availableTo,
    this.createTime,
    this.categoryName,
    this.shopName,
    this.shopImage,
  });

  factory DishModel.fromJson(Map<String, dynamic> json) =>
      _$DishModelFromJson(json);
  Map<String, dynamic> toJson() => _$DishModelToJson(this);

  bool get isAvailable => status == 1;
  double get priceValue => double.tryParse(price) ?? 0.0;
  bool get isInStock => stock > 0;

  String get formattedPrice => '¥${priceValue.toStringAsFixed(2)}';

  // 获取显示图片URL
  String get displayImage {
    // 如果未提供图片或是本地路径（以 / 开头），使用随机网络图片
    if (image == null || image?.startsWith('/') == true) {
      final index = (id - 1) % _randomImageUrls.length;
      return _randomImageUrls[index];
    }
    // 如果已经是完整的URL，直接返回
    return image ?? _defaultFoodImage;
  }

  // 可选评分字段（若后端未提供则返回 null）
  double? get rating => null;

  DishModel copyWith({
    int? id,
    String? name,
    String? price,
    String? image,
    String? description,
    int? status,
    int? categoryId,
    int? stock,
    int? sales,
    String? availableFrom,
    String? availableTo,
    String? createTime,
    String? categoryName,
    String? shopName,
    String? shopImage,
  }) {
    return DishModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      image: image ?? this.image,
      description: description ?? this.description,
      status: status ?? this.status,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      sales: sales ?? this.sales,
      availableFrom: availableFrom ?? this.availableFrom,
      availableTo: availableTo ?? this.availableTo,
      createTime: createTime ?? this.createTime,
      categoryName: categoryName ?? this.categoryName,
      shopName: shopName ?? this.shopName,
      shopImage: shopImage ?? this.shopImage,
    );
  }
}

@JsonSerializable()
class CategoryModel {
  final int id;
  final String name;
  final int sortOrder;
  final String? icon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.icon,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryModelToJson(this);
}
