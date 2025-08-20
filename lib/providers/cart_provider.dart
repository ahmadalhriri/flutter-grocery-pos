import 'package:flutter/material.dart';
import 'package:grocery_pos/models/cart_item.dart';
import 'package:grocery_pos/models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get total => _items.fold(0.0, (sum, item) => sum + item.total);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  void addItem(Product product, {int quantity = 1}) {
    if (product.isWeightBased) {
      return;
    }

    final existingIndex = _items.indexWhere(
      (item) => item.product.id == product.id && !item.product.isWeightBased,
    );

    if (existingIndex >= 0) {
      final existingItem = _items[existingIndex];
      final newQuantity = existingItem.quantity + quantity;
      final availableStock = (product.stockQuantity as num).toInt();

      if (newQuantity <= availableStock) {
        _items[existingIndex] = existingItem.copyWith(quantity: newQuantity);
      } else {
        _items[existingIndex] = existingItem.copyWith(quantity: availableStock);
      }
    } else {
      final availableStock = (product.stockQuantity as num).toInt();
      if (quantity <= availableStock) {
        _items.add(CartItem(product: product, quantity: quantity));
      } else {
        _items.add(CartItem(product: product, quantity: availableStock));
      }
    }

    notifyListeners();
  }

  void addWeightBasedItem(CartItem cartItem) {
    _items.add(cartItem);
    notifyListeners();
  }

  void removeItem(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final item = _items[index];
      final availableStock = (item.product.stockQuantity as num).toInt();
      if (quantity <= availableStock && quantity > 0) {
        _items[index] = item.copyWith(quantity: quantity);
      } else if (quantity <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // دالة جديدة لتحديث الوزن للمنتجات وزن
  void updateWeight(int productId, double weight) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final item = _items[index];
      final availableStock = (item.product.stockQuantity as num).toDouble();
      if (weight <= availableStock && weight > 0) {
        final actualPrice = item.product.unitPrice != null
            ? item.product.unitPrice! * weight
            : null;
        _items[index] = item.copyWith(weight: weight, actualPrice: actualPrice);
      } else if (weight <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  bool get isEmpty => _items.isEmpty;

  bool get isNotEmpty => _items.isNotEmpty;

  bool get hasSufficientStock {
    for (final item in _items) {
      if (item.product.isWeightBased) {
        final availableStock = (item.product.stockQuantity as num).toDouble();
        final requiredWeight = item.weight ?? 0.0;
        if (requiredWeight > availableStock) {
          return false;
        }
      } else {
        final availableStock = (item.product.stockQuantity as num).toInt();
        if (item.quantity > availableStock) {
          return false;
        }
      }
    }
    return true;
  }

  List<CartItem> get itemsWithInsufficientStock {
    return _items.where((item) {
      if (item.product.isWeightBased) {
        final availableStock = (item.product.stockQuantity as num).toDouble();
        final requiredWeight = item.weight ?? 0.0;
        return requiredWeight > availableStock;
      } else {
        final availableStock = (item.product.stockQuantity as num).toInt();
        return item.quantity > availableStock;
      }
    }).toList();
  }

  void updateItemsWithProductData(List<Product> updatedProducts) {
    for (int i = 0; i < _items.length; i++) {
      final updatedProduct = updatedProducts.firstWhere(
        (p) => p.id == _items[i].product.id,
        orElse: () => _items[i].product,
      );

      if (updatedProduct != _items[i].product) {
        _items[i] = _items[i].copyWith(product: updatedProduct);
      }
    }
    notifyListeners();
  }
}
