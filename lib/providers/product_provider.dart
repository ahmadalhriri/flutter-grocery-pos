import 'package:flutter/material.dart';
import 'package:grocery_pos/models/product.dart';
import 'package:grocery_pos/services/database_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool?
  _weightBasedFilter; // null = all, true = weight-based only, false = piece-based only
  bool _isLoading = false;

  List<Product> get products => _products;
  List<Product> get filteredProducts => _filteredProducts;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;

  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await DatabaseService.instance.getAllProducts();
      _applyFilters();
    } catch (e) {
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      final id = await DatabaseService.instance.insertProduct(product);
      final newProduct = product.copyWith(id: id);
      _products.add(newProduct);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await DatabaseService.instance.updateProduct(product);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = product;
        _applyFilters();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await DatabaseService.instance.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      _applyFilters();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting product: $e');
      rethrow;
    }
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    try {
      return await DatabaseService.instance.getProductByBarcode(barcode);
    } catch (e) {
      debugPrint('Error getting product by barcode: $e');
      return null;
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      return await DatabaseService.instance.searchProducts(query);
    } catch (e) {
      debugPrint('Error searching products: $e');
      return [];
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setWeightBasedFilter(bool isWeightBased) {
    _weightBasedFilter = isWeightBased;
    _applyFilters();
    notifyListeners();
  }

  void clearWeightBasedFilter() {
    _weightBasedFilter = null;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          product.barcode.contains(_searchQuery);

      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;

      final matchesWeightFilter =
          _weightBasedFilter == null ||
          product.isWeightBased == _weightBasedFilter;

      return matchesSearch && matchesCategory && matchesWeightFilter;
    }).toList();
  }

  List<String> get categories {
    final categories = _products.map((p) => p.category).toSet().toList();
    categories.sort();
    return ['All', ...categories];
  }

  Future<void> updateStock(int productId, dynamic newQuantity) async {
    try {
      await DatabaseService.instance.updateStock(productId, newQuantity);
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          stockQuantity: newQuantity,
          updatedAt: DateTime.now(),
        );
        _applyFilters();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating stock: $e');
      rethrow;
    }
  }
}
