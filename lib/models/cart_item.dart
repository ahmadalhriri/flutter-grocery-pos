import 'package:grocery_pos/models/product.dart';

class CartItem {
  final Product product;
  final int quantity;
  final double price;
  final double? weight; // For weight-based products
  final double?
  actualPrice; // Actual calculated price for weight-based products

  CartItem({
    required this.product,
    required this.quantity,
    double? price,
    this.weight,
    this.actualPrice,
  }) : price = price ?? product.price;

  double get total {
    if (product.isWeightBased && weight != null && actualPrice != null) {
      return actualPrice!;
    }
    return price * quantity;
  }

  String get displayText {
    if (product.isWeightBased && weight != null) {
      return '${product.name} | ${weight!.toStringAsFixed(3)} ${product.unitType.arabicName} × ${product.unitPrice?.toStringAsFixed(2)}ل.س/${product.unitType.arabicName}';
    }
    return '${product.name} | $quantity قطعة × ${price.toStringAsFixed(2)} ل.س';
  }

  String get priceDisplayText {
    if (product.isWeightBased && actualPrice != null) {
      return '${actualPrice!.toStringAsFixed(2)} ل.س';
    }
    return '${total.toStringAsFixed(2)} ل.س';
  }

  CartItem copyWith({
    Product? product,
    int? quantity,
    double? price,
    double? weight,
    double? actualPrice,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      weight: weight ?? this.weight,
      actualPrice: actualPrice ?? this.actualPrice,
    );
  }

  @override
  String toString() {
    if (product.isWeightBased && weight != null) {
      return 'CartItem(product: ${product.name}, weight: $weight, actualPrice: $actualPrice, total: $total)';
    }
    return 'CartItem(product: ${product.name}, quantity: $quantity, price: $price, total: $total)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.product.id == product.id;
  }

  @override
  int get hashCode => product.id.hashCode;
}
