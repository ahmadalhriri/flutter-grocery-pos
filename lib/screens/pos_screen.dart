import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:grocery_pos/providers/cart_provider.dart';
import 'package:grocery_pos/providers/product_provider.dart';
import 'package:grocery_pos/providers/sales_provider.dart';
import 'package:grocery_pos/models/sale.dart';
import 'package:grocery_pos/models/product.dart';
import 'package:grocery_pos/widgets/cart_item_widget.dart';
import 'package:grocery_pos/widgets/weight_input_dialog.dart';
import 'package:grocery_pos/models/cart_item.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final _customerNameController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // سيتم تهيئة الكاميرا عند الحاجة
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نقطة البيع'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => _showBarcodeScanner(),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showProductSearch(),
          ),
        ],
      ),
      body: Column(
        children: [
          // عناصر السلة
          Expanded(
            flex: 2,
            child: Consumer<CartProvider>(
              builder: (context, cartProvider, child) {
                if (cartProvider.isEmpty) {
                  return _buildEmptyCart();
                }
                return _buildCartItems(cartProvider);
              },
            ),
          ),

          // الإجمالي والإجراءات
          _buildTotalAndActions(),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'السلة فارغة',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'امسح المنتجات أو ابحث لإضافة عناصر',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.icon(
                onPressed: () => _showBarcodeScanner(),
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('مسح الباركود'),
              ),
              FilledButton.icon(
                onPressed: () => _showProductSearch(),
                icon: const Icon(Icons.search),
                label: const Text('بحث عن منتجات'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartItems(CartProvider cartProvider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'عناصر السلة (${cartProvider.itemCount})',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () => _clearCart(cartProvider),
                icon: const Icon(Icons.clear_all),
                label: const Text('تفريغ'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: cartProvider.items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = cartProvider.items[index];
              return CartItemWidget(
                item: item,
                onQuantityChanged: (quantity) {
                  cartProvider.updateQuantity(item.product.id!, quantity);
                },
                onRemove: () {
                  cartProvider.removeItem(item.product.id!);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTotalAndActions() {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الإجمالي:',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${cartProvider.total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: cartProvider.isEmpty
                      ? null
                      : () => _completeSale(cartProvider),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'إتمام البيع',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBarcodeScanner() {
    // التحقق من النظام لتحديد طريقة المسح
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux) {
      // إظهار إدخال يدوي للباركود في أنظمة سطح المكتب
      _showManualBarcodeInput();
    } else {
      // استخدام كاميرا المسح في الأجهزة المحمولة
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
      );
    }
  }

  void _showManualBarcodeInput() {
    final barcodeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('أدخل الباركود'),
        content: TextField(
          controller: barcodeController,
          decoration: const InputDecoration(
            labelText: 'الباركود',
            hintText: 'أدخل باركود المنتج',
          ),
          autofocus: true,
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              Navigator.pop(context);
              _processBarcode(value);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (barcodeController.text.isNotEmpty) {
                Navigator.pop(context);
                _processBarcode(barcodeController.text);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _showProductSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProductSearchScreen()),
    );
  }

  void _clearCart(CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تفريغ السلة'),
        content: const Text(
          'هل أنت متأكد أنك تريد تفريغ جميع العناصر من السلة؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              cartProvider.clear();
              Navigator.pop(context);
            },
            child: const Text('تفريغ'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeSale(CartProvider cartProvider) async {
    if (!cartProvider.hasSufficientStock) {
      _showInsufficientStockDialog(cartProvider);
      return;
    }

    final sale = Sale(
      items: cartProvider.items,
      total: cartProvider.total,
      customerName: _customerNameController.text.trim().isEmpty
          ? null
          : _customerNameController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    try {
      final salesProvider = Provider.of<SalesProvider>(context, listen: false);
      await salesProvider.addSale(sale);

      if (mounted) {
        cartProvider.clear();
        _customerNameController.clear();
        _notesController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم إتمام البيع! الإجمالي: \$${sale.total.toStringAsFixed(2)}',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إتمام البيع: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _processBarcode(String barcode) async {
    try {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      final product = await productProvider.getProductByBarcode(barcode);

      if (product != null) {
        await _addProductToCartFromPOS(product);
      } else {
        if (mounted) {
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('المنتج غير موجود: $barcode'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في معالجة الباركود: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addProductToCartFromPOS(Product product) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    if (product.isWeightBased) {
      // إظهار حوار إدخال الوزن للمنتجات المعتمدة على الوزن
      final result = await showDialog<Map<String, double>>(
        context: context,
        builder: (context) => WeightInputDialog(product: product),
      );

      if (result != null && mounted) {
        final weight = result['weight']!;
        final calculatedPrice = result['price']!;

        final cartItem = CartItem(
          product: product,
          quantity: 1, // للمنتجات بالوزن تكون الكمية دائمًا 1
          price: calculatedPrice,
          weight: weight,
          actualPrice: calculatedPrice,
        );

        cartProvider.addWeightBasedItem(cartItem);

        HapticFeedback.mediumImpact();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تمت إضافة: ${product.name} (${weight.toStringAsFixed(3)} ${product.unitType.arabicName})',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // المنتج العادي - إضافة عادية
      cartProvider.addItem(product);

      if (mounted) {
        HapticFeedback.mediumImpact();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تمت الإضافة: ${product.name}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  void _showInsufficientStockDialog(CartProvider cartProvider) {
    final insufficientItems = cartProvider.itemsWithInsufficientStock;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المخزون غير كافٍ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('العناصر التالية مخزونها غير كافٍ:'),
            const SizedBox(height: 16),
            ...insufficientItems.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '• ${item.product.name}: طلب ${item.quantity}، متوفر ${item.product.stockQuantity}',
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
}

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مسح الباركود'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _processBarcode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),
          // طبقة تظليل على منطقة المسح
          Center(
            child: Container(
              width: 250,
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processBarcode(String barcode) async {
    try {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      final product = await productProvider.getProductByBarcode(barcode);

      if (product != null) {
        await _addProductToCartFromScanner(product);
      } else {
        if (mounted) {
          HapticFeedback.heavyImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('المنتج غير موجود: $barcode'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في معالجة الباركود: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addProductToCartFromScanner(Product product) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    if (product.isWeightBased) {
      // إظهار حوار إدخال الوزن للمنتجات المعتمدة على الوزن
      final result = await showDialog<Map<String, double>>(
        context: context,
        builder: (context) => WeightInputDialog(product: product),
      );

      if (result != null && mounted) {
        final weight = result['weight']!;
        final calculatedPrice = result['price']!;

        final cartItem = CartItem(
          product: product,
          quantity: 1, // للمنتجات بالوزن تكون الكمية دائماً 1
          price: calculatedPrice,
          weight: weight,
          actualPrice: calculatedPrice,
        );

        cartProvider.addWeightBasedItem(cartItem);

        HapticFeedback.mediumImpact();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تمت الإضافة: ${product.name} (${weight.toStringAsFixed(3)} ${product.unitType.arabicName})',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // منتج عادي - إضافة عادية
      cartProvider.addItem(product);

      if (mounted) {
        HapticFeedback.mediumImpact();
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تمت الإضافة: ${product.name}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }
}

class ProductSearchScreen extends StatefulWidget {
  const ProductSearchScreen({super.key});

  @override
  State<ProductSearchScreen> createState() => _ProductSearchScreenState();
}

class _ProductSearchScreenState extends State<ProductSearchScreen> {
  final _searchController = TextEditingController();
  List<Product> _searchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchProducts(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      final results = await productProvider.searchProducts(query);

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في البحث عن المنتجات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('بحث المنتجات'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الباركود...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                _searchProducts(value);
              },
            ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                ? Center(
                    child: Text(
                      _searchController.text.isEmpty
                          ? 'ابحث عن منتجات لإضافتها للسلة'
                          : 'لم يتم العثور على منتجات',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final product = _searchResults[index];
                      return ListTile(
                        title: Text(product.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الباركود: ${product.barcode} • ${product.getStockDisplayText()}',
                            ),
                            if (product.isWeightBased)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.purple.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'البيع بالوزن',
                                  style: TextStyle(
                                    color: Colors.purple.shade700,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: Text(
                          product.getDisplayPrice(),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                        ),
                        onTap: () {
                          _addProductToCartFromSearch(product);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _addProductToCartFromSearch(Product product) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    if (product.isWeightBased) {
      // إظهار حوار إدخال الوزن للمنتجات المعتمدة على الوزن
      final result = await showDialog<Map<String, double>>(
        context: context,
        builder: (context) => WeightInputDialog(product: product),
      );

      if (result != null && mounted) {
        final weight = result['weight']!;
        final calculatedPrice = result['price']!;

        final cartItem = CartItem(
          product: product,
          quantity: 1, // للمنتجات بالوزن تكون الكمية دائماً 1
          price: calculatedPrice,
          weight: weight,
          actualPrice: calculatedPrice,
        );

        cartProvider.addWeightBasedItem(cartItem);

        Navigator.pop(context);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تمت الإضافة: ${product.name} (${weight.toStringAsFixed(3)} ${product.unitType.arabicName})',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      // منتج عادي - إضافة عادية
      cartProvider.addItem(product);
      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تمت الإضافة: ${product.name}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
