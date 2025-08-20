import 'package:flutter/material.dart';
import 'package:grocery_pos/models/product.dart';

class WeightInputDialog extends StatefulWidget {
  final Product product;

  const WeightInputDialog({super.key, required this.product});

  @override
  State<WeightInputDialog> createState() => _WeightInputDialogState();
}

class _WeightInputDialogState extends State<WeightInputDialog> {
  final _weightController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  double _calculatedPrice = 0.0;

  @override
  void initState() {
    super.initState();
    _weightController.addListener(_calculatePrice);
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _calculatePrice() {
    final weight = double.tryParse(_weightController.text);
    if (weight != null &&
        widget.product.unitPrice != null &&
        widget.product.unitPrice! > 0) {
      setState(() {
        _calculatedPrice = weight * widget.product.unitPrice!;
      });
    } else {
      setState(() {
        _calculatedPrice = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.product.isWeightBased ||
        widget.product.unitPrice == null ||
        widget.product.unitPrice! <= 0) {
      return AlertDialog(
        title: const Text('خطأ'),
        content: const Text(
          'المنتج غير صالح للبيع بالوزن أو لا يحتوي على سعر الوحدة الوزنية.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text('إدخال الوزن - ${widget.product.name}'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'السعر: ${widget.product.unitPrice?.toStringAsFixed(2)} ل.س/${widget.product.unitType.arabicName}',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'المخزون المتاح: ${widget.product.stockQuantity} ${widget.product.unitType.arabicName}',
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(
                  labelText:
                      'الوزن المطلوب (${widget.product.unitType.arabicName})',
                  border: const OutlineInputBorder(),
                  suffixText: widget.product.unitType.arabicName,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'يرجى إدخال الوزن';
                  }
                  final weight = double.tryParse(value);
                  if (weight == null || weight <= 0) {
                    return 'يرجى إدخال وزن صحيح';
                  }
                  final availableStock = (widget.product.stockQuantity as num)
                      .toDouble();
                  if (weight > availableStock) {
                    return 'الوزن المطلوب أكبر من المتاح في المخزون';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'أوزان سريعة:',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _getQuickWeights().map((weight) {
                  return SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      onPressed: () {
                        _weightController.text = weight.toString();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        minimumSize: Size.zero,
                      ),
                      child: Text(
                        '$weight ${widget.product.unitType.symbol}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  border: Border.all(color: Colors.green.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'السعر المحسوب:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${_calculatedPrice.toStringAsFixed(2)} ل.س',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final weight = double.parse(_weightController.text);
              Navigator.pop(context, {
                'weight': weight,
                'price': _calculatedPrice,
              });
            }
          },
          child: const Text('إضافة للسلة'),
        ),
      ],
    );
  }

  List<double> _getQuickWeights() {
    if (widget.product.unitType == UnitType.kg) {
      return [0.25, 0.5, 0.75, 1.0, 1.5, 2.0, 2.5, 3.0];
    } else {
      return [100, 200, 250, 500, 750, 1000];
    }
  }
}
