import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/product.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('products.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ProductTable (
        BarcodeNo TEXT PRIMARY KEY,
        ProductName TEXT NOT NULL,
        Category TEXT NOT NULL,
        UnitPrice REAL NOT NULL,
        TaxRate INTEGER NOT NULL,
        Price REAL NOT NULL,
        StockInfo INTEGER
      )
    ''');
  }

  // Create
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert(
      'ProductTable',
      product.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort, // Duplicate barkod engelleme
    );
  }

  // Read All
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final result = await db.query('ProductTable', orderBy: 'ProductName ASC');
    return result.map((map) => Product.fromMap(map)).toList();
  }

  // Read by Barcode
  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await database;
    final maps = await db.query(
      'ProductTable',
      where: 'BarcodeNo = ?',
      whereArgs: [barcode],
    );
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  // Update
  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'ProductTable',
      product.toMap(),
      where: 'BarcodeNo = ?',
      whereArgs: [product.barcodeNo],
    );
  }

  // Delete
  Future<int> deleteProduct(String barcode) async {
    final db = await database;
    return await db.delete(
      'ProductTable',
      where: 'BarcodeNo = ?',
      whereArgs: [barcode],
    );
  }
}