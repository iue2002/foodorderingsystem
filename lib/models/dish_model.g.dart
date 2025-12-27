// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dish_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DishModel _$DishModelFromJson(Map<String, dynamic> json) => $checkedCreate(
  'DishModel',
  json,
  ($checkedConvert) {
    final val = DishModel(
      id: $checkedConvert('id', (v) => (v as num).toInt()),
      name: $checkedConvert('name', (v) => v as String),
      price: $checkedConvert('price', (v) => v as String),
      image: $checkedConvert('image', (v) => v as String?),
      description: $checkedConvert('description', (v) => v as String?),
      status: $checkedConvert('status', (v) => (v as num).toInt()),
      categoryId: $checkedConvert('category_id', (v) => (v as num).toInt()),
      stock: $checkedConvert('stock', (v) => (v as num).toInt()),
      sales: $checkedConvert('sales', (v) => (v as num).toInt()),
      availableFrom: $checkedConvert('available_from', (v) => v as String?),
      availableTo: $checkedConvert('available_to', (v) => v as String?),
      createTime: $checkedConvert('create_time', (v) => v as String?),
      categoryName: $checkedConvert('category_name', (v) => v as String?),
      shopName: $checkedConvert('shop_name', (v) => v as String?),
      shopImage: $checkedConvert('shop_image', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'categoryId': 'category_id',
    'availableFrom': 'available_from',
    'availableTo': 'available_to',
    'createTime': 'create_time',
    'categoryName': 'category_name',
    'shopName': 'shop_name',
    'shopImage': 'shop_image',
  },
);

Map<String, dynamic> _$DishModelToJson(DishModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'price': instance.price,
  'image': instance.image,
  'description': instance.description,
  'status': instance.status,
  'category_id': instance.categoryId,
  'stock': instance.stock,
  'sales': instance.sales,
  'available_from': instance.availableFrom,
  'available_to': instance.availableTo,
  'create_time': instance.createTime,
  'category_name': instance.categoryName,
  'shop_name': instance.shopName,
  'shop_image': instance.shopImage,
};

CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CategoryModel', json, ($checkedConvert) {
      final val = CategoryModel(
        id: $checkedConvert('id', (v) => (v as num).toInt()),
        name: $checkedConvert('name', (v) => v as String),
        sortOrder: $checkedConvert('sort_order', (v) => (v as num).toInt()),
        icon: $checkedConvert('icon', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'sortOrder': 'sort_order'});

Map<String, dynamic> _$CategoryModelToJson(CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sort_order': instance.sortOrder,
      'icon': instance.icon,
    };
