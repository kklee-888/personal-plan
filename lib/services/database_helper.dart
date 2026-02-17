import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/receipt_item_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN shopName TEXT');
      await db.execute('ALTER TABLE transactions ADD COLUMN address TEXT');

      await db.execute('''
        CREATE TABLE receipt_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          transactionId INTEGER NOT NULL,
          name TEXT NOT NULL,
          quantity REAL NOT NULL,
          pricePerUnit REAL NOT NULL,
          total REAL NOT NULL,
          FOREIGN KEY (transactionId) REFERENCES transactions (id) ON DELETE CASCADE
        )
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        type TEXT NOT NULL,
        shopName TEXT,
        address TEXT
      )
    ''');

    // Receipt items table
    await db.execute('''
      CREATE TABLE receipt_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transactionId INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        pricePerUnit REAL NOT NULL,
        total REAL NOT NULL,
        FOREIGN KEY (transactionId) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        iconCode INTEGER NOT NULL,
        colorValue INTEGER NOT NULL,
        isDefault INTEGER NOT NULL
      )
    ''');

    // Insert default categories
    final defaultCategories = CategoryModel.getDefaultCategories();
    for (var category in defaultCategories) {
      await db.insert('categories', category.toMap());
    }
  }

  // Transaction CRUD operations
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    return await db.transaction((txn) async {
      final id = await txn.insert('transactions', transaction.toMap());

      for (var item in transaction.items) {
        await txn.insert(
            'receipt_items', item.copyWith(transactionId: id).toMap());
      }

      return id;
    });
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final result = await db.query(
      'transactions',
      orderBy: 'date DESC',
    );

    List<TransactionModel> transactions = [];
    for (var map in result) {
      final items = await _getReceiptItems(map['id'] as int);
      transactions.add(TransactionModel.fromMap(map, items: items));
    }
    return transactions;
  }

  Future<List<ReceiptItemModel>> _getReceiptItems(int transactionId) async {
    final db = await database;
    final result = await db.query(
      'receipt_items',
      where: 'transactionId = ?',
      whereArgs: [transactionId],
    );
    return result.map((map) => ReceiptItemModel.fromMap(map)).toList();
  }

  Future<List<TransactionModel>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );

    List<TransactionModel> transactions = [];
    for (var map in result) {
      final items = await _getReceiptItems(map['id'] as int);
      transactions.add(TransactionModel.fromMap(map, items: items));
    }
    return transactions;
  }

  Future<List<TransactionModel>> getTransactionsByCategory(
    String category,
  ) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'date DESC',
    );

    List<TransactionModel> transactions = [];
    for (var map in result) {
      final items = await _getReceiptItems(map['id'] as int);
      transactions.add(TransactionModel.fromMap(map, items: items));
    }
    return transactions;
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await database;
    return await db.transaction((txn) async {
      final count = await txn.update(
        'transactions',
        transaction.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );

      // Simple approach: delete existing items and re-insert
      await txn.delete(
        'receipt_items',
        where: 'transactionId = ?',
        whereArgs: [transaction.id],
      );

      for (var item in transaction.items) {
        await txn.insert('receipt_items',
            item.copyWith(transactionId: transaction.id).toMap());
      }

      return count;
    });
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    // receipt_items will be deleted automatically due to ON DELETE CASCADE
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Analytics queries
  Future<Map<String, double>> getCategoryTotals(
    DateTime start,
    DateTime end,
    String type,
  ) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT category, SUM(amount) as total
      FROM transactions
      WHERE date BETWEEN ? AND ? AND type = ?
      GROUP BY category
      ORDER BY total DESC
    ''', [start.toIso8601String(), end.toIso8601String(), type]);

    return Map.fromEntries(
      result.map((row) => MapEntry(
            row['category'] as String,
            row['total'] as double,
          )),
    );
  }

  Future<Map<String, double>> getMonthlyTotals(String type) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT strftime('%Y-%m', date) as month, SUM(amount) as total
      FROM transactions
      WHERE type = ?
      GROUP BY month
      ORDER BY month DESC
      LIMIT 12
    ''', [type]);

    return Map.fromEntries(
      result.map((row) => MapEntry(
            row['month'] as String,
            row['total'] as double,
          )),
    );
  }

  Future<double> getTotalByType(
      String type, DateTime start, DateTime end) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(amount) as total
      FROM transactions
      WHERE type = ? AND date BETWEEN ? AND ?
    ''', [type, start.toIso8601String(), end.toIso8601String()]);

    return (result.first['total'] as double?) ?? 0.0;
  }

  // Category CRUD operations
  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final db = await database;
    final result = await db.query('categories');
    return result.map((map) => CategoryModel.fromMap(map)).toList();
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete(
      'categories',
      where: 'id = ? AND isDefault = 0',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
