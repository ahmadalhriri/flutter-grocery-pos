import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:grocery_pos/providers/product_provider.dart';
import 'package:grocery_pos/models/product.dart';
import 'package:grocery_pos/widgets/product_form_dialog.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final GlobalKey _filterKey = GlobalKey();
  double _filterHeight = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
      _calculateFilterHeight();
    });
  }

  void _calculateFilterHeight() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox =
          _filterKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final height = renderBox.size.height;
        if (height != _filterHeight) {
          setState(() {
            _filterHeight = height;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('المنتجات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'إضافة منتج',
            onPressed: () => _showAddProductDialog(),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<ProductProvider>(
          builder: (context, productProvider, child) {
            if (productProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (productProvider.filteredProducts.isEmpty) {
              return _buildEmptyState();
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final filterHeight = _filterHeight > 0 ? _filterHeight : null;
                final listHeight = filterHeight != null
                    ? constraints.maxHeight - filterHeight
                    : constraints.maxHeight * 0.6;

                return Column(
                  children: [
                    // فلتر البحث مع مفتاح لقياس الارتفاع
                    Container(
                      key: _filterKey,
                      child: _buildSearchAndFilter(productProvider),
                    ),
                    SizedBox(
                      height: listHeight,
                      child: _buildProductsList(productProvider),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد منتجات حتى الآن',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'أضف منتجك الأول للبدء',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _showAddProductDialog(),
              icon: const Icon(Icons.add),
              label: const Text('إضافة منتج'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter(ProductProvider productProvider) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'ابحث عن المنتجات...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: productProvider.setSearchQuery,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: productProvider.categories.length,
                    itemBuilder: (context, index) {
                      final category = productProvider.categories[index];
                      final isSelected =
                          category == productProvider.selectedCategory;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            productProvider.setSelectedCategory(category);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.filter_alt),
                tooltip: 'فلتر إضافي',
                onSelected: (value) {
                  switch (value) {
                    case 'weight_based':
                      productProvider.setWeightBasedFilter(true);
                      break;
                    case 'piece_based':
                      productProvider.setWeightBasedFilter(false);
                      break;
                    case 'all':
                      productProvider.clearWeightBasedFilter();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'all',
                    child: Row(
                      children: [
                        Icon(Icons.all_inclusive),
                        SizedBox(width: 8),
                        Text('جميع المنتجات'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'weight_based',
                    child: Row(
                      children: [
                        Icon(Icons.scale),
                        SizedBox(width: 8),
                        Text('المنتجات المباعة بالوزن'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'piece_based',
                    child: Row(
                      children: [
                        Icon(Icons.inventory_2),
                        SizedBox(width: 8),
                        Text('المنتجات المباعة بالقطعة'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList(ProductProvider productProvider) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: productProvider.filteredProducts.length,
      itemBuilder: (context, index) {
        final product = productProvider.filteredProducts[index];
        return _ProductCard(
          product: product,
          onEdit: () => _showEditProductDialog(product),
          onDelete: () => _showDeleteConfirmation(product),
        );
      },
    );
  }

  void _showAddProductDialog() {
    showDialog(
      context: context,
      builder: (context) => const ProductFormDialog(),
    );
  }

  void _showEditProductDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) => ProductFormDialog(product: product),
    );
  }

  void _showDeleteConfirmation(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل أنت متأكد من حذف المنتج "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                final productProvider = Provider.of<ProductProvider>(
                  context,
                  listen: false,
                );
                await productProvider.deleteProduct(product.id!);

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم حذف المنتج بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('خطأ في حذف المنتج: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(product.category),
          child: Text(
            product.name[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          product.name,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('الباركود: ${product.barcode}'),
            Text('التصنيف: ${product.category}'),
            Text(
              product.getDisplayPrice(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (product.isWeightBased) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
              const SizedBox(height: 2),
            ],
            Text(
              product.getStockDisplayText(),
              style: TextStyle(
                color: _getStockColor(product),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 18),
                  tooltip: 'تعديل',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 2, minHeight: 2),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete, size: 18),
                  tooltip: 'حذف',
                  color: Colors.red,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 2, minHeight: 2),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStockColor(Product product) {
    if (product.isWeightBased) {
      double stock;
      if (product.stockQuantity is int) {
        stock = (product.stockQuantity as int).toDouble();
      } else if (product.stockQuantity is double) {
        stock = product.stockQuantity as double;
      } else {
        stock = 0.0;
      }

      if (stock <= 0) return Colors.red;
      if (stock < 1.0) return Colors.orange;
      return Colors.green;
    } else {
      int stock;
      if (product.stockQuantity is int) {
        stock = product.stockQuantity as int;
      } else if (product.stockQuantity is double) {
        stock = (product.stockQuantity as double).round();
      } else {
        stock = 0;
      }

      if (stock == 0) return Colors.red;
      if (stock < 10) return Colors.orange;
      return Colors.green;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'beverages':
        return Colors.blue;
      case 'snacks':
        return Colors.orange;
      case 'dairy':
        return Colors.yellow.shade700;
      case 'fruits':
        return Colors.green;
      case 'vegetables':
        return Colors.lightGreen;
      case 'meat':
        return Colors.red;
      case 'bakery':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }
}
