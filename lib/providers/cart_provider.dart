import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dish_model.dart';
// order_model not used here; removed to silence analyzer

class CartItem {
  final DishModel dish;
  int quantity;
  String? selectedSpecs; // 规格选择（如：大份、辣度等）

  CartItem({required this.dish, required this.quantity, this.selectedSpecs});

  Map<String, dynamic> toJson() {
    return {
      'dish': dish.toJson(),
      'quantity': quantity,
      'selectedSpecs': selectedSpecs,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      dish: DishModel.fromJson(json['dish']),
      quantity: json['quantity'],
      selectedSpecs: json['selectedSpecs'],
    );
  }

  // 计算单项小计
  double get subtotal {
    return double.parse(dish.price) * quantity;
  }

  // 复制并修改数量
  CartItem copyWith({DishModel? dish, int? quantity, String? selectedSpecs}) {
    return CartItem(
      dish: dish ?? this.dish,
      quantity: quantity ?? this.quantity,
      selectedSpecs: selectedSpecs ?? this.selectedSpecs,
    );
  }
}

class CartProvider with ChangeNotifier {
  static const String _cartKey = 'cart_items';
  List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  // 获取购物车商品数量
  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  // 获取购物车商品种类数
  int get uniqueItemCount => _items.length;

  // 检查购物车是否为空
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  // 计算购物车总价
  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  // 初始化购物车，从本地存储加载数据
  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);

      if (cartJson != null) {
        final List<dynamic> cartList = jsonDecode(cartJson);
        _items = cartList.map((item) => CartItem.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading cart: $e');
      _items = [];
    }
  }

  // 保存购物车到本地存储
  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(_items.map((item) => item.toJson()).toList());
      await prefs.setString(_cartKey, cartJson);
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  // 添加商品到购物车
  Future<void> addItem(
    DishModel dish, {
    int quantity = 1,
    String? selectedSpecs,
  }) async {
    // 检查商品是否已存在
    final existingIndex = _items.indexWhere(
      (item) => item.dish.id == dish.id && item.selectedSpecs == selectedSpecs,
    );

    if (existingIndex != -1) {
      // 商品已存在，增加数量
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + quantity,
      );
    } else {
      // 商品不存在，添加新项
      _items.add(
        CartItem(dish: dish, quantity: quantity, selectedSpecs: selectedSpecs),
      );
    }

    await _saveCart();
    notifyListeners();
  }

  // 更新商品数量
  Future<void> updateItemQuantity(
    int dishId,
    int quantity, {
    String? selectedSpecs,
  }) async {
    if (quantity <= 0) {
      await removeItem(dishId, selectedSpecs: selectedSpecs);
      return;
    }

    final index = _items.indexWhere(
      (item) => item.dish.id == dishId && item.selectedSpecs == selectedSpecs,
    );

    if (index != -1) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      await _saveCart();
      notifyListeners();
    }
  }

  // 增加商品数量
  Future<void> increaseQuantity(int dishId, {String? selectedSpecs}) async {
    final item = getItem(dishId, selectedSpecs: selectedSpecs);
    if (item != null) {
      await updateItemQuantity(
        dishId,
        item.quantity + 1,
        selectedSpecs: selectedSpecs,
      );
      notifyListeners();
    }
  }

  // 减少商品数量
  Future<void> decreaseQuantity(int dishId, {String? selectedSpecs}) async {
    final item = getItem(dishId, selectedSpecs: selectedSpecs);
    if (item != null && item.quantity > 1) {
      await updateItemQuantity(
        dishId,
        item.quantity - 1,
        selectedSpecs: selectedSpecs,
      );
      notifyListeners();
    } else {
      await removeItem(dishId, selectedSpecs: selectedSpecs);
    }
  }

  // 删除商品
  Future<void> removeItem(int dishId, {String? selectedSpecs}) async {
    _items.removeWhere(
      (item) => item.dish.id == dishId && item.selectedSpecs == selectedSpecs,
    );
    await _saveCart();
    notifyListeners();
  }

  // 清空购物车
  Future<void> clearCart() async {
    _items.clear();
    await _saveCart();
    notifyListeners();
  }

  // 获取指定商品信息
  CartItem? getItem(int dishId, {String? selectedSpecs}) {
    try {
      return _items.firstWhere(
        (item) => item.dish.id == dishId && item.selectedSpecs == selectedSpecs,
      );
    } catch (e) {
      return null;
    }
  }

  // 检查商品是否在购物车中
  bool isInCart(int dishId, {String? selectedSpecs}) {
    return _items.any(
      (item) => item.dish.id == dishId && item.selectedSpecs == selectedSpecs,
    );
  }

  // 获取商品在购物车中的数量
  int getItemQuantity(int dishId, {String? selectedSpecs}) {
    final item = getItem(dishId, selectedSpecs: selectedSpecs);
    return item?.quantity ?? 0;
  }

  // 将购物车转换为订单项列表（用于提交订单）
  List<Map<String, dynamic>> toOrderItems() {
    return _items
        .map(
          (item) => {
            'dishId': item.dish.id,
            'quantity': item.quantity,
            'price': item.dish.price, // 确保使用当前价格
          },
        )
        .toList();
  }

  // 批量添加商品（用于订单复制等功能）
  Future<void> addItems(List<CartItem> items) async {
    for (final item in items) {
      await addItem(
        item.dish,
        quantity: item.quantity,
        selectedSpecs: item.selectedSpecs,
      );
    }
    notifyListeners();
  }

  // 合并另一个购物车
  Future<void> mergeWith(List<CartItem> otherItems) async {
    for (final item in otherItems) {
      final existingIndex = _items.indexWhere(
        (cartItem) =>
            cartItem.dish.id == item.dish.id &&
            cartItem.selectedSpecs == item.selectedSpecs,
      );

      if (existingIndex != -1) {
        _items[existingIndex] = _items[existingIndex].copyWith(
          quantity: _items[existingIndex].quantity + item.quantity,
        );
      } else {
        _items.add(item);
      }
    }

    await _saveCart();
    notifyListeners();
  }

  // 验证购物车（检查商品是否仍然有效、价格是否有变动等）
  Future<List<String>> validateCart(Function(int, String?) getDishPrice) async {
    final List<String> issues = [];
    final List<CartItem> validItems = [];

    for (final item in _items) {
      try {
        // 这里应该调用API验证商品是否还存在并获取最新价格
        final currentPrice = getDishPrice(item.dish.id, item.selectedSpecs);

        if (currentPrice != null) {
          // 如果价格有变动，创建新的商品对象
          if (currentPrice != item.dish.price) {
            final updatedDish = item.dish.copyWith(price: currentPrice);
            validItems.add(item.copyWith(dish: updatedDish));
            issues.add('${item.dish.name} 价格已更新');
          } else {
            validItems.add(item);
          }
        } else {
          issues.add('${item.dish.name} 已下架');
        }
      } catch (e) {
        issues.add('${item.dish.name} 验证失败');
      }
    }

    _items = validItems;
    await _saveCart();
    notifyListeners();

    return issues;
  }

  // 应用优惠券后的价格
  double calculateTotalWithCoupon(double discountAmount) {
    final total = totalPrice;
    final discountedTotal = total - discountAmount;
    return discountedTotal > 0 ? discountedTotal : 0.0;
  }

  // 计算税费（如果需要）
  double calculateTax(double taxRate) {
    return totalPrice * taxRate;
  }

  // 计算配送费（这里可以添加复杂的配送费计算逻辑）
  double calculateDeliveryFee({
    double? minOrderFreeDelivery,
    double? standardDeliveryFee,
  }) {
    if (minOrderFreeDelivery != null && totalPrice >= minOrderFreeDelivery) {
      return 0.0;
    }
    return standardDeliveryFee ?? 5.0; // 默认5元配送费
  }
}
