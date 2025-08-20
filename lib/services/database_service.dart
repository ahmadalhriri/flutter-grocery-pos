import 'dart:async';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import 'package:grocery_pos/models/product.dart';
import 'package:grocery_pos/models/sale.dart';
import 'package:grocery_pos/models/cart_item.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _database = await _initDB('grocery_pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, filePath);

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      ),
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE products ADD COLUMN isWeightBased INTEGER DEFAULT 0',
      );
      await db.execute('ALTER TABLE products ADD COLUMN unitPrice REAL');
      await db.execute(
        'ALTER TABLE products ADD COLUMN unitType TEXT DEFAULT "kg"',
      );

      await db.execute('ALTER TABLE sale_items ADD COLUMN weight REAL');
      await db.execute('ALTER TABLE sale_items ADD COLUMN actualPrice REAL');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        barcode TEXT UNIQUE NOT NULL,
        price REAL NOT NULL,
        stockQuantity REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT,
        isWeightBased INTEGER DEFAULT 0,
        unitPrice REAL,
        unitType TEXT DEFAULT 'kg',
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total REAL NOT NULL,
        createdAt TEXT NOT NULL,
        customerName TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        saleId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        weight REAL,
        actualPrice REAL,
        FOREIGN KEY (saleId) REFERENCES sales (id) ON DELETE CASCADE,
        FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_products_barcode ON products (barcode)');
    await db.execute(
      'CREATE INDEX idx_products_category ON products (category)',
    );
    await db.execute('CREATE INDEX idx_sales_created_at ON sales (createdAt)');
    await db.execute(
      'CREATE INDEX idx_sale_items_sale_id ON sale_items (saleId)',
    );
  }

  // العمليات على المنتجات
  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
    );
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'name LIKE ? OR barcode LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateStock(int productId, dynamic newQuantity) async {
    final db = await instance.database;
    return await db.update(
      'products',
      {
        'stockQuantity': newQuantity,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<List<Product>> getWeightBasedProducts() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'isWeightBased = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<List<Product>> getNonWeightBasedProducts() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'isWeightBased = ? OR isWeightBased IS NULL',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  // العمليات على المبيعات
  Future<int> insertSale(Sale sale) async {
    final db = await instance.database;

    // تحقق من كفاية المخزون لكل عنصر في البيع
    for (final item in sale.items) {
      if (item.product.isWeightBased) {
        final currentStock = (item.product.stockQuantity as num).toDouble();
        final weightSold = item.weight ?? item.quantity.toDouble();
        if (currentStock < weightSold) {
          throw Exception('الكمية غير كافية للمنتج: ${item.product.name}');
        }
      } else {
        final currentStock = (item.product.stockQuantity as num).toInt();
        if (currentStock < item.quantity) {
          throw Exception('الكمية غير كافية للمنتج: ${item.product.name}');
        }
      }
    }

    final saleId = await db.insert('sales', sale.toMap());

    for (final item in sale.items) {
      await db.insert('sale_items', {
        'saleId': saleId,
        'productId': item.product.id,
        'quantity': item.quantity,
        'price': item.price,
        'weight': item.weight,
        'actualPrice': item.actualPrice,
      });

      if (item.product.isWeightBased) {
        final currentStock = (item.product.stockQuantity as num).toDouble();
        final weightSold = item.weight ?? item.quantity.toDouble();
        final newStock = currentStock - weightSold;
        await updateStock(item.product.id!, newStock);
      } else {
        final currentStock = (item.product.stockQuantity as num).toInt();
        final newStock = currentStock - item.quantity;
        await updateStock(item.product.id!, newStock);
      }
    }

    return saleId;
  }

  Future<List<Sale>> getAllSales() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sales',
      orderBy: 'createdAt DESC',
    );

    final sales = <Sale>[];
    for (final map in maps) {
      final sale = Sale.fromMap(map);
      final items = await getSaleItems(sale.id!);
      sales.add(sale.copyWith(items: items));
    }

    return sales;
  }

  Future<List<CartItem>> getSaleItems(int saleId) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sale_items',
      where: 'saleId = ?',
      whereArgs: [saleId],
    );

    final items = <CartItem>[];
    for (final map in maps) {
      final product = await getProductById(map['productId'] as int);
      if (product != null) {
        items.add(
          CartItem(
            product: product,
            quantity: map['quantity'] as int,
            price: (map['price'] as num).toDouble(),
            weight: (map['weight'] as num?)?.toDouble(),
            actualPrice: (map['actualPrice'] as num?)?.toDouble(),
          ),
        );
      }
    }

    return items;
  }

  Future<Product?> getProductById(int id) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Sale>> getSalesByDateRange(DateTime start, DateTime end) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sales',
      where: 'createdAt BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'createdAt DESC',
    );

    final sales = <Sale>[];
    for (final map in maps) {
      final sale = Sale.fromMap(map);
      final items = await getSaleItems(sale.id!);
      sales.add(sale.copyWith(items: items));
    }

    return sales;
  }

  Future<double> getTotalSalesByDateRange(DateTime start, DateTime end) async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      '''
      SELECT SUM(total) as total FROM sales 
      WHERE createdAt BETWEEN ? AND ?
    ''',
      [start.toIso8601String(), end.toIso8601String()],
    );

    return (maps.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<List<String>> getAllCategories() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      distinct: true,
      columns: ['category'],
    );
    return maps.map((map) => map['category'] as String).toList();
  }

  Future<void> close() async {
    final db = await instance.database;
    await db.close();
  }
}
