import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import '../models/restaurant_table.dart';
import '../models/order.dart';
import '../models/order_item.dart';

/// Acceso centralizado a la base de datos local SQLite.
/// Todo lo que la app guarda localmente pasa por aquí.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'piquitowon.db');

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        // Activa el chequeo de llaves foráneas (apagado por defecto en sqflite).
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE tables (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number INTEGER NOT NULL,
        floor INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'libre'
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_id INTEGER NOT NULL,
        date_time TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'abierto',
        total REAL NOT NULL DEFAULT 0,
        synced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (table_id) REFERENCES tables (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        note TEXT,
        unit_price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products (id)
      )
    ''');
  }

  // ---------- PRODUCTS ----------

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return db.insert('products', product.toMap()..remove('id'));
  }

  Future<List<Product>> getProducts({bool onlyActive = true}) async {
    final db = await database;
    final maps = await db.query(
      'products',
      where: onlyActive ? 'active = 1' : null,
      orderBy: 'category, name',
    );
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  // ---------- TABLES ----------

  Future<int> insertTable(RestaurantTable table) async {
    final db = await database;
    return db.insert('tables', table.toMap()..remove('id'));
  }

  Future<List<RestaurantTable>> getTables({int? floor}) async {
    final db = await database;
    final maps = await db.query(
      'tables',
      where: floor != null ? 'floor = ?' : null,
      whereArgs: floor != null ? [floor] : null,
      orderBy: 'floor, number',
    );
    return maps.map((m) => RestaurantTable.fromMap(m)).toList();
  }

  Future<int> updateTableStatus(int tableId, String status) async {
    final db = await database;
    return db.update(
      'tables',
      {'status': status},
      where: 'id = ?',
      whereArgs: [tableId],
    );
  }

  // ---------- ORDERS ----------

  Future<int> insertOrder(Order order) async {
    final db = await database;
    return db.insert('orders', order.toMap()..remove('id'));
  }

  Future<List<Order>> getOpenOrders() async {
    final db = await database;
    final maps = await db.query(
      'orders',
      where: 'status = ?',
      whereArgs: [OrderStatus.open],
      orderBy: 'date_time DESC',
    );
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  /// Devuelve el pedido abierto de una mesa, si existe.
  Future<Order?> getOpenOrderForTable(int tableId) async {
    final db = await database;
    final maps = await db.query(
      'orders',
      where: 'table_id = ? AND status = ?',
      whereArgs: [tableId, OrderStatus.open],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Order.fromMap(maps.first);
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final maps = await db.query('orders', orderBy: 'date_time DESC');
    return maps.map((m) => Order.fromMap(m)).toList();
  }

  Future<int> updateOrder(Order order) async {
    final db = await database;
    return db.update(
      'orders',
      order.toMap(),
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  Future<int> closeOrder(int orderId, double total) async {
    final db = await database;
    return db.update(
      'orders',
      {'status': OrderStatus.closed, 'total': total},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  // ---------- ORDER ITEMS ----------

  Future<int> insertOrderItem(OrderItem item) async {
    final db = await database;
    return db.insert('order_items', item.toMap()..remove('id'));
  }

  Future<List<OrderItem>> getOrderItems(int orderId) async {
    final db = await database;
    final maps = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return maps.map((m) => OrderItem.fromMap(m)).toList();
  }

  Future<int> deleteOrderItem(int itemId) async {
    final db = await database;
    return db.delete('order_items', where: 'id = ?', whereArgs: [itemId]);
  }

  /// Recalcula y guarda el total de un pedido sumando sus ítems.
  Future<double> recalculateOrderTotal(int orderId) async {
    final items = await getOrderItems(orderId);
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);
    final db = await database;
    await db.update(
      'orders',
      {'total': total},
      where: 'id = ?',
      whereArgs: [orderId],
    );
    return total;
  }
}
