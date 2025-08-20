enum UnitType {
  kg('كيلوغرام', 'kg'),
  gram('جرام', 'g');

  const UnitType(this.arabicName, this.symbol);
  final String arabicName;
  final String symbol;
}

class Product {
  final int? id;
  final String name;
  final String barcode;
  final double price;
  final dynamic stockQuantity; // Can be int for pieces or double for weight
  final String category;
  final String? description;
  final bool isWeightBased;
  final double? unitPrice; // Price per unit weight (e.g., per kg)
  final UnitType unitType;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    this.id,
    required this.name,
    required this.barcode,
    required this.price,
    required this.stockQuantity,
    required this.category,
    this.description,
    this.isWeightBased = false,
    this.unitPrice,
    this.unitType = UnitType.kg,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'barcode': barcode,
      'price': price,
      'stockQuantity': stockQuantity,
      'category': category,
      'description': description,
      'isWeightBased': isWeightBased ? 1 : 0,
      'unitPrice': unitPrice,
      'unitType': unitType.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      barcode: map['barcode'] as String,
      price: (map['price'] as num).toDouble(),
      stockQuantity: map['stockQuantity'],
      category: map['category'] as String,
      description: map['description'] as String?,
      isWeightBased: (map['isWeightBased'] as int?) == 1,
      unitPrice: (map['unitPrice'] as num?)?.toDouble(),
      unitType: UnitType.values.firstWhere(
        (e) => e.name == map['unitType'],
        orElse: () => UnitType.kg,
      ),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? barcode,
    double? price,
    dynamic stockQuantity,
    String? category,
    String? description,
    bool? isWeightBased,
    double? unitPrice,
    UnitType? unitType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      price: price ?? this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      category: category ?? this.category,
      description: description ?? this.description,
      isWeightBased: isWeightBased ?? this.isWeightBased,
      unitPrice: unitPrice ?? this.unitPrice,
      unitType: unitType ?? this.unitType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods for weight-based products
  double convertToKg(double weight) {
    switch (unitType) {
      case UnitType.kg:
        return weight;
      case UnitType.gram:
        return weight / 1000;
    }
  }

  double convertFromKg(double weightInKg) {
    switch (unitType) {
      case UnitType.kg:
        return weightInKg;
      case UnitType.gram:
        return weightInKg * 1000;
    }
  }

  double calculateWeightPrice(double weight) {
    if (!isWeightBased || unitPrice == null) return price;
    return weight * unitPrice!;
  }

  String getDisplayPrice() {
    if (isWeightBased && unitPrice != null) {
      return '${unitPrice!.toStringAsFixed(2)} ل.س/${unitType.arabicName}';
    }
    return '${price.toStringAsFixed(2)} ل.س';
  }

  String getStockDisplayText() {
    if (isWeightBased) {
      return '$stockQuantity ${unitType.arabicName}';
    }
    return '$stockQuantity قطعة';
  }

  @override
  String toString() {
    return 'Product(id: $id, name: $name, barcode: $barcode, price: $price, stockQuantity: $stockQuantity, category: $category, isWeightBased: $isWeightBased)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Product && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
