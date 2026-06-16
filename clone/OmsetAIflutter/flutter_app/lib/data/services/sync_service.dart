import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local/database_helper.dart';
import '../datasources/remote/api_service.dart';
import '../local/hive_service.dart';

class SyncService {
  final ApiService _apiService;
  final DatabaseHelper _db;

  SyncService(this._apiService, this._db);

  // Sync pending transactions
  Future<SyncResult> syncPendingTransactions() async {
    int successCount = 0;
    int failCount = 0;
    final errors = <String>[];

    try {
      final pendingTransactions = await _db.getPendingTransactions();

      for (final transaction in pendingTransactions) {
        try {
          // Send to backend
          await _apiService.checkout(transaction.toJson());

          // Delete from pending queue
          await _db.deletePendingTransaction(transaction.id);
          successCount++;
        } catch (e) {
          // Update error
          await _db.updatePendingTransactionError(
            transaction.id,
            e.toString(),
          );
          failCount++;
          errors.add('Transaction ${transaction.id}: ${e.toString()}');
        }
      }
    } catch (e) {
      errors.add('Sync error: ${e.toString()}');
    }

    return SyncResult(
      successCount: successCount,
      failCount: failCount,
      errors: errors,
    );
  }

  // Sync queue items (product CRUD operations)
  Future<SyncResult> syncQueue() async {
    int successCount = 0;
    int failCount = 0;
    final errors = <String>[];

    try {
      final queueItems = await _db.getSyncQueue();

      for (final item in queueItems) {
        try {
          final action = item['action'] as String;
          final entityType = item['entity_type'] as String;
          final entityId = item['entity_id'] as String;
          final data = item['data'] as Map<String, dynamic>;

          if (entityType == 'product') {
            switch (action) {
              case 'create':
                await _apiService.createProduct(data);
                break;
              case 'update':
                await _apiService.updateProduct(entityId, data);
                break;
              case 'delete':
                await _apiService.deleteProduct(entityId);
                break;
            }
          }

          // Delete from queue
          await _db.deleteSyncQueueItem(item['id'] as int);
          successCount++;
        } catch (e) {
          // Update error
          await _db.updateSyncQueueError(
            item['id'] as int,
            e.toString(),
          );
          failCount++;
          errors.add('Queue item ${item['id']}: ${e.toString()}');
        }
      }
    } catch (e) {
      errors.add('Sync queue error: ${e.toString()}');
    }

    return SyncResult(
      successCount: successCount,
      failCount: failCount,
      errors: errors,
    );
  }

  // Full sync
  Future<SyncResult> syncAll() async {
    final transactionResult = await syncPendingTransactions();
    final queueResult = await syncQueue();

    // Update last sync time
    await HiveService.saveLastSyncTime(DateTime.now());

    return SyncResult(
      successCount: transactionResult.successCount + queueResult.successCount,
      failCount: transactionResult.failCount + queueResult.failCount,
      errors: [...transactionResult.errors, ...queueResult.errors],
    );
  }

  // Get sync status
  Future<SyncStatus> getSyncStatus() async {
    final pendingTransactions = await _db.getPendingTransactions();
    final queueItems = await _db.getSyncQueue();
    final lastSyncTime = HiveService.getLastSyncTime();

    return SyncStatus(
      pendingTransactionCount: pendingTransactions.length,
      pendingQueueCount: queueItems.length,
      lastSyncTime: lastSyncTime,
      hasPendingItems: pendingTransactions.isNotEmpty || queueItems.isNotEmpty,
    );
  }
}

class SyncResult {
  final int successCount;
  final int failCount;
  final List<String> errors;

  SyncResult({
    required this.successCount,
    required this.failCount,
    required this.errors,
  });

  bool get hasErrors => failCount > 0;
  bool get isSuccess => failCount == 0;
  int get totalCount => successCount + failCount;
}

class SyncStatus {
  final int pendingTransactionCount;
  final int pendingQueueCount;
  final DateTime? lastSyncTime;
  final bool hasPendingItems;

  SyncStatus({
    required this.pendingTransactionCount,
    required this.pendingQueueCount,
    this.lastSyncTime,
    required this.hasPendingItems,
  });

  int get totalPendingCount => pendingTransactionCount + pendingQueueCount;
}

// Sync Service Provider
final syncServiceProvider = Provider<SyncService>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final db = DatabaseHelper.instance;
  return SyncService(apiService, db);
});

// Sync Status Provider
final syncStatusProvider = FutureProvider<SyncStatus>((ref) async {
  final syncService = ref.watch(syncServiceProvider);
  return await syncService.getSyncStatus();
});
