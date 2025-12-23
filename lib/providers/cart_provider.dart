import 'package:flutter/foundation.dart';

class CartItem {
  final int dishId;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.dishId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  void add(int dishId, String name, double price, [int qty = 1]) {
    if (_items.containsKey(dishId)) {
      _items[dishId]!.quantity += qty;
    } else {
      _items[dishId] = CartItem(
        dishId: dishId,
        name: name,
        price: price,
        quantity: qty,
      );
    }
    notifyListeners();
  }

  void remove(int dishId) {
    _items.remove(dishId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  double get total =>
      _items.values.fold(0.0, (s, e) => s + e.price * e.quantity);
}
