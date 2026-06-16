import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart' as models;
import '../models/product.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (kIsWeb) throw UnsupportedError('SQLite not supported on web');
    if (_database != null) return _database!;
    _database = await _initDB('omzetai.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pending_transactions (
        id TEXT PRIMARY KEY, user_id TEXT NOT NULL, total REAL NOT NULL,
        payment_method TEXT NOT NULL, items TEXT NOT NULL, created_at TEXT NOT NULL,
        notes TEXT, retry_count INTEGER DEFAULT 0, last_error TEXT,
        created_locally_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE transactions_cache (
        id TEXT PRIMARY KEY, user_id TEXT NOT NULL, total REAL NOT NULL,
        payment_method TEXT NOT NULL, items TEXT NOT NULL, created_at TEXT NOT NULL,
        notes TEXT, is_synced INTEGER DEFAULT 1, is_void INTEGER DEFAULT 0,
        void_reason TEXT, cached_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE products_cache (
        id TEXT PRIMARY KEY, nama TEXT NOT NULL, harga REAL NOT NULL,
        stok INTEGER NOT NULL, kategori TEXT, barcode TEXT, deskripsi TEXT,
        created_at TEXT, updated_at TEXT, cached_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT, action TEXT NOT NULL,
        entity_type TEXT NOT NULL, entity_id TEXT NOT NULL, data TEXT NOT NULL,
        created_at TEXT NOT NULL, retry_count INTEGER DEFAULT 0, last_error TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY, user_id TEXT NOT NULL, kategori TEXT NOT NULL,
        deskripsi TEXT NOT NULL, jumlah REAL NOT NULL, tanggal TEXT NOT NULL,
        catatan TEXT, is_synced INTEGER DEFAULT 0, sync_error TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add is_void and void_reason columns to transactions_cache
      try {
        await db.execute('ALTER TABLE transactions_cache ADD COLUMN is_void INTEGER DEFAULT 0');
        await db.execute('ALTER TABLE transactions_cache ADD COLUMN void_reason TEXT');
      } catch (_) {}
      // Create expenses table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
          id TEXT PRIMARY KEY, user_id TEXT NOT NULL, kategori TEXT NOT NULL,
          deskripsi TEXT NOT NULL, jumlah REAL NOT NULL, tanggal TEXT NOT NULL,
          catatan TEXT, is_synced INTEGER DEFAULT 0, sync_error TEXT,
          created_at TEXT NOT NULL
        )
      ''');
    }
  }

  // ── Pending Transactions ──────────────────────────────────────────────────

  Future<int> insertPendingTransaction(models.Transaction transaction) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.insert('pending_transactions', {
      'id': transaction.id,
      'user_id': transaction.userId,
      'total': transaction.total,
      'payment_method': transaction.paymentMethod,
      'items': '[]',
      'created_at': transaction.createdAt.toIso8601String(),
      'notes': transaction.notes,
      'retry_count': 0,
      'last_error': null,
      'created_locally_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<models.Transaction>> getPendingTransactions() async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      final result = await db.query('pending_transactions', orderBy: 'created_at ASC');
      return result.map((json) => models.Transaction(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        total: json['total'] as double,
        paymentMethod: json['payment_method'] as String,
        items: [],
        createdAt: DateTime.parse(json['created_at'] as String),
        notes: json['notes'] as String?,
        isSynced: false,
        syncError: json['last_error'] as String?,
      )).toList();
    } catch (_) { return []; }
  }

  Future<int> deletePendingTransaction(String id) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.delete('pending_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updatePendingTransactionError(String id, String error) async {
    if (kIsWeb) return 0;
    final db = await database;
    return await db.update('pending_transactions', {'last_error': error}, where: 'id = ?', whereArgs: [id]);
  }

  // ── Products Cache ────────────────────────────────────────────────────────

  Future<int> insertProductCache(Product product) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.insert('products_cache', {
        'id': product.id,
        'nama': product.nama,
        'harga': product.harga,
        'stok': product.stok,
        'kategori': product.kategori,
        'barcode': product.barcode,
        'deskripsi': product.deskripsi,
        'created_at': product.createdAt?.toIso8601String(),
        'updated_at': product.updatedAt?.toIso8601String(),
        'cached_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) { return 0; }
  }

  Future<List<Product>> getProductsCache() async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      final result = await db.query('products_cache');
      return result.map((json) => Product(
        id: json['id'] as String,
        nama: json['nama'] as String,
        harga: json['harga'] as double,
        stok: json['stok'] as int,
        kategori: json['kategori'] as String?,
        barcode: json['barcode'] as String?,
        deskripsi: json['deskripsi'] as String?,
        createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : null,
        updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
      )).toList();
    } catch (_) { return []; }
  }

  Future<int> clearProductsCache() async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.delete('products_cache');
    } catch (_) { return 0; }
  }

  // ── Transactions Cache ────────────────────────────────────────────────────

  Future<int> cacheTransaction(models.Transaction transaction) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.insert('transactions_cache', {
        'id': transaction.id,
        'user_id': transaction.userId,
        'total': transaction.total,
        'payment_method': transaction.paymentMethod,
        'items': '[]',
        'created_at': transaction.createdAt.toIso8601String(),
        'notes': transaction.notes,
        'is_synced': transaction.isSynced ? 1 : 0,
        'is_void': transaction.isVoid ? 1 : 0,
        'void_reason': transaction.voidReason,
        'cached_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) { return 0; }
  }

  Future<List<models.Transaction>> getCachedTransactions() async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      final result = await db.query('transactions_cache', orderBy: 'created_at DESC');
      return result.map((json) => models.Transaction(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        total: json['total'] as double,
        paymentMethod: json['payment_method'] as String,
        items: [],
        createdAt: DateTime.parse(json['created_at'] as String),
        notes: json['notes'] as String?,
        isSynced: (json['is_synced'] as int? ?? 1) == 1,
        isVoid: (json['is_void'] as int? ?? 0) == 1,
        voidReason: json['void_reason'] as String?,
      )).toList();
    } catch (_) { return []; }
  }

  /// Mark a transaction as void locally
  Future<int> markTransactionAsVoid(String id, String reason) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.update(
        'transactions_cache',
        {'is_void': 1, 'void_reason': reason},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (_) { return 0; }
  }

  Future<int> markTransactionAsSynced(String id) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      await deletePendingTransaction(id);
      return await db.update('transactions_cache', {'is_synced': 1}, where: 'id = ?', whereArgs: [id]);
    } catch (_) { return 0; }
  }

  Future<int> clearTransactionsCache() async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.delete('transactions_cache');
    } catch (_) { return 0; }
  }

  // ── Sync Queue ────────────────────────────────────────────────────────────

  Future<int> addToSyncQueue({
    required String action,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.insert('sync_queue', {
        'action': action,
        'entity_type': entityType,
        'entity_id': entityId,
        'data': data.toString(),
        'created_at': DateTime.now().toIso8601String(),
        'retry_count': 0,
        'last_error': null,
      });
    } catch (_) { return 0; }
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      return await db.query('sync_queue', orderBy: 'created_at ASC');
    } catch (_) { return []; }
  }

  Future<int> deleteSyncQueueItem(int id) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
    } catch (_) { return 0; }
  }

  Future<int> updateSyncQueueError(int id, String error) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.update('sync_queue', {'last_error': error}, where: 'id = ?', whereArgs: [id]);
    } catch (_) { return 0; }
  }

  // ── Expenses ──────────────────────────────────────────────────────────────

  Future<int> insertExpense(Expense expense) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.insert('expenses', {
        'id': expense.id,
        'user_id': expense.userId,
        'kategori': expense.kategori,
        'deskripsi': expense.deskripsi,
        'jumlah': expense.jumlah,
        'tanggal': expense.tanggal.toIso8601String(),
        'catatan': expense.catatan,
        'is_synced': expense.isSynced ? 1 : 0,
        'sync_error': expense.syncError,
        'created_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (_) { return 0; }
  }

  Future<List<Expense>> getExpenses() async {
    if (kIsWeb) return [];
    try {
      final db = await database;
      final result = await db.query('expenses', orderBy: 'tanggal DESC');
      return result.map((json) => Expense(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        kategori: json['kategori'] as String,
        deskripsi: json['deskripsi'] as String,
        jumlah: json['jumlah'] as double,
        tanggal: DateTime.parse(json['tanggal'] as String),
        catatan: json['catatan'] as String?,
        isSynced: (json['is_synced'] as int? ?? 0) == 1,
        syncError: json['sync_error'] as String?,
      )).toList();
    } catch (_) { return []; }
  }

  Future<int> updateExpense(Expense expense) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.update(
        'expenses',
        {
          'kategori': expense.kategori,
          'deskripsi': expense.deskripsi,
          'jumlah': expense.jumlah,
          'tanggal': expense.tanggal.toIso8601String(),
          'catatan': expense.catatan,
          'is_synced': expense.isSynced ? 1 : 0,
        },
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    } catch (_) { return 0; }
  }

  Future<int> deleteExpense(String id) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
    } catch (_) { return 0; }
  }

  Future<int> markExpenseAsSynced(String id) async {
    if (kIsWeb) return 0;
    try {
      final db = await database;
      return await db.update(
        'expenses',
        {'is_synced': 1, 'sync_error': null},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (_) { return 0; }
  }

  // ── Clear All ─────────────────────────────────────────────────────────────

  Future<void> clearAllData() async {
    if (kIsWeb) return;
    try {
      final db = await database;
      await db.delete('pending_transactions');
      await db.delete('transactions_cache');
      await db.delete('products_cache');
      await db.delete('sync_queue');
      await db.delete('expenses');
    } catch (_) {}
  }

  Future<void> close() async {
    if (kIsWeb) return;
    if (_database != null) await _database!.close();
  }
}
