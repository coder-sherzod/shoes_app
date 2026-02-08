
import 'package:flutter/material.dart';
import '../../core/models/shoe_model.dart';
import 'package:collection/collection.dart';

class CartItem {
  final ShoeModel shoe;
  final int size;
  int quantity;

  CartItem({
    required this.shoe,
    required this.size,
    this.quantity = 1,
  });
  
  double get totalPrice => shoe.price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalPrice => _items.fold(0, (total, item) => total + item.totalPrice);
  int get totalItems => _items.fold(0, (total, item) => total + item.quantity);

  void addToCart(ShoeModel shoe, int size) {
    // Ayni mahsulot va ayni o'lcham borligini tekshiramiz
    final existingItem = _items.firstWhereOrNull(
      (item) => item.shoe.id == shoe.id && item.size == size
    );

    if (existingItem != null) {
      existingItem.quantity++;
    } else {
      _items.add(CartItem(shoe: shoe, size: size));
    }
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _items.remove(item);
    notifyListeners();
  }

  void incrementQuantity(CartItem item) {
    item.quantity++;
    notifyListeners();
  }

  void decrementQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(item);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
