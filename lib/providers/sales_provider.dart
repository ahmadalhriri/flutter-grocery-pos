import 'package:flutter/material.dart';
import 'package:grocery_pos/models/sale.dart';
import 'package:grocery_pos/services/database_service.dart';

class SalesProvider extends ChangeNotifier {
  List<Sale> _sales = [];
  bool _isLoading = false;

  List<Sale> get sales => _sales;
  bool get isLoading => _isLoading;

  Future<void> loadSales() async {
    _isLoading = true;
    notifyListeners();

    try {
      _sales = await DatabaseService.instance.getAllSales();
    } catch (e) {
      debugPrint('Error loading sales: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> addSale(Sale sale) async {
    try {
      final id = await DatabaseService.instance.insertSale(sale);
      final newSale = sale.copyWith(id: id);
      _sales.insert(0, newSale); // Add to beginning of list
      notifyListeners();
      return id;
    } catch (e) {
      debugPrint('Error adding sale: $e');
      rethrow;
    }
  }

  Future<List<Sale>> getSalesByDateRange(DateTime start, DateTime end) async {
    try {
      return await DatabaseService.instance.getSalesByDateRange(start, end);
    } catch (e) {
      debugPrint('Error getting sales by date range: $e');
      return [];
    }
  }

  Future<double> getTotalSalesByDateRange(DateTime start, DateTime end) async {
    try {
      return await DatabaseService.instance
          .getTotalSalesByDateRange(start, end);
    } catch (e) {
      debugPrint('Error getting total sales by date range: $e');
      return 0.0;
    }
  }

  // Get today's sales
  Future<List<Sale>> getTodaySales() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await getSalesByDateRange(startOfDay, endOfDay);
  }

  // Get this month's sales
  Future<List<Sale>> getThisMonthSales() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    return await getSalesByDateRange(startOfMonth, endOfMonth);
  }

  // Get total sales for today
  Future<double> getTodayTotal() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    return await getTotalSalesByDateRange(startOfDay, endOfDay);
  }

  // Get total sales for this month
  Future<double> getThisMonthTotal() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 1);

    return await getTotalSalesByDateRange(startOfMonth, endOfMonth);
  }

  // Get sales statistics
  Map<String, dynamic> getSalesStats() {
    if (_sales.isEmpty) {
      return {
        'totalSales': 0,
        'totalRevenue': 0.0,
        'averageOrderValue': 0.0,
        'topSellingProducts': <String, int>{},
      };
    }

    final totalSales = _sales.length;
    final totalRevenue = _sales.fold(0.0, (sum, sale) => sum + sale.total);
    final averageOrderValue = totalRevenue / totalSales;

    // Calculate top selling products
    final productSales = <String, int>{};
    for (final sale in _sales) {
      for (final item in sale.items) {
        final productName = item.product.name;
        productSales[productName] =
            (productSales[productName] ?? 0) + item.quantity;
      }
    }

    // Sort products by sales quantity
    final sortedProducts = productSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topSellingProducts = Map.fromEntries(sortedProducts.take(5));

    return {
      'totalSales': totalSales,
      'totalRevenue': totalRevenue,
      'averageOrderValue': averageOrderValue,
      'topSellingProducts': topSellingProducts,
    };
  }

  // Get sales by period (daily, weekly, monthly)
  Map<String, double> getSalesByPeriod(String period) {
    final salesByPeriod = <String, double>{};

    for (final sale in _sales) {
      String periodKey;

      switch (period) {
        case 'daily':
          periodKey =
              '${sale.createdAt.year}-${sale.createdAt.month.toString().padLeft(2, '0')}-${sale.createdAt.day.toString().padLeft(2, '0')}';
          break;
        case 'weekly':
          final weekStart = sale.createdAt
              .subtract(Duration(days: sale.createdAt.weekday - 1));
          periodKey =
              '${weekStart.year}-W${weekStart.difference(DateTime(weekStart.year)).inDays ~/ 7 + 1}';
          break;
        case 'monthly':
          periodKey =
              '${sale.createdAt.year}-${sale.createdAt.month.toString().padLeft(2, '0')}';
          break;
        default:
          periodKey =
              '${sale.createdAt.year}-${sale.createdAt.month.toString().padLeft(2, '0')}-${sale.createdAt.day.toString().padLeft(2, '0')}';
      }

      salesByPeriod[periodKey] = (salesByPeriod[periodKey] ?? 0.0) + sale.total;
    }

    return salesByPeriod;
  }
}
