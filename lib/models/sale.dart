import 'package:grocery_pos/models/cart_item.dart';

class Sale {
  final int? id;
  final List<CartItem> items;
  final double total;
  final DateTime createdAt;
  final String? customerName;
  final String? notes;

  Sale({
    this.id,
    required this.items,
    required this.total,
    DateTime? createdAt,
    this.customerName,
    this.notes,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total': total,
      'createdAt': createdAt.toIso8601String(),
      'customerName': customerName,
      'notes': notes,
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as int?,
      total: (map['total'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      customerName: map['customerName'] as String?,
      notes: map['notes'] as String?,
      items: [], // Items will be loaded separately
    );
  }

  Sale copyWith({
    int? id,
    List<CartItem>? items,
    double? total,
    DateTime? createdAt,
    String? customerName,
    String? notes,
  }) {
    return Sale(
      id: id ?? this.id,
      items: items ?? this.items,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
      customerName: customerName ?? this.customerName,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'Sale(id: $id, items: ${items.length}, total: $total, createdAt: $createdAt)';
  }
}
