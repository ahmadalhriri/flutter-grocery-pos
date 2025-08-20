import 'package:flutter/material.dart';
import 'package:grocery_pos/models/cart_item.dart';

class CartItemWidget extends StatelessWidget {
  final CartItem item;
  final Function(dynamic) onQuantityChanged; // يقبل int أو double
  final VoidCallback onRemove;

  const CartItemWidget({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    bool isWeightBased = item.product.isWeightBased;

    final quantityDisplay = isWeightBased
        ? (item.weight ?? 0.0).toStringAsFixed(3)
        : item.quantity.toString();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Barcode: ${item.product.barcode}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  Text(
                    '${item.price.toStringAsFixed(2)} ل.س',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  Text(
                    'الإجمالي: ${item.total.toStringAsFixed(2)} ل.س',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),

                  // نص المخزون
                  Text(
                    item.product.getStockDisplayText(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isWeightBased
                          ? Theme.of(context).colorScheme.outline
                          : (item.product.stockQuantity?.toInt() ?? 0) <
                                item.quantity
                          ? Colors.red
                          : Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // عرض الوزن أو العدد أسفل نص المخزون
                  Text(
                    isWeightBased
                        ? 'الوزن: $quantityDisplay ${item.product.unitType.arabicName}'
                        : 'العدد: $quantityDisplay',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  if (isWeightBased)
                    Text(
                      'السعر: ${item.product.unitPrice?.toStringAsFixed(2)} ل.س/${item.product.unitType.arabicName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isWeightBased && item.actualPrice != null) ...[
                    Text(
                      '${item.actualPrice!.toStringAsFixed(2)} ل.س',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ] else
                    ...[],
                ],
              ),
            ),

            Expanded(
              flex: 2,
              child: isWeightBased
                  ? Center(
                      child: Text(
                        'البيع بالوزن',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: item.quantity > 1
                                  ? () => onQuantityChanged(item.quantity - 1)
                                  : null,
                              icon: const Icon(Icons.remove),
                              style: IconButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                              ),
                            ),
                            IconButton(
                              onPressed:
                                  item.quantity <
                                      (item.product.stockQuantity?.toInt() ?? 0)
                                  ? () => onQuantityChanged(item.quantity + 1)
                                  : null,
                              icon: const Icon(Icons.add),
                              style: IconButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainer,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: onRemove,
                          icon: const Icon(Icons.delete_outline),
                          color: Colors.red,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
