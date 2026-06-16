import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction.dart' as models;
import '../../data/datasources/remote/api_service.dart';
import '../../data/local/database_helper.dart';
import '../../data/services/bluetooth_service.dart';
import 'connectivity_provider.dart';

class TransactionsState {
  final List<models.Transaction> transactions;
  final bool isLoading;
  final String? error;

  TransactionsState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
  });

  TransactionsState copyWith({
    List<models.Transaction>? transactions,
    bool? isLoading,
    String? error,
  }) {
    return TransactionsState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TransactionsNotifier extends StateNotifier<TransactionsState> {
  final ApiService _apiService;
  final Ref _ref;

  TransactionsNotifier(this._apiService, this._ref) : super(TransactionsState());

  Future<void> loadTransactions({bool forceRefresh = false}) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline || forceRefresh) {
        // Try to fetch from API
        try {
          final transactions = await _apiService.getTransactions();

          // Cache to local database
          for (var transaction in transactions) {
            await DatabaseHelper.instance.cacheTransaction(transaction);
          }

          state = state.copyWith(
            transactions: transactions,
            isLoading: false,
          );
        } catch (e) {
          // If API fails, load from cache
          await _loadFromCache();
        }
      } else {
        // Offline: Load from cache
        await _loadFromCache();
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> _loadFromCache() async {
    try {
      final cachedTransactions = await DatabaseHelper.instance.getCachedTransactions();
      final pendingTransactions = await DatabaseHelper.instance.getPendingTransactions();

      // Combine cached and pending transactions
      final allTransactions = [...cachedTransactions, ...pendingTransactions];
      
      // Sort by date (newest first)
      allTransactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      state = state.copyWith(
        transactions: allTransactions,
        isLoading: false,
        error: 'Menampilkan data offline',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal memuat data: ${e.toString()}',
      );
    }
  }

  List<models.Transaction> filterByPaymentMethod(String method) {
    if (method == 'Semua') {
      return state.transactions;
    }
    return state.transactions
        .where((t) => t.paymentMethod.toLowerCase() == method.toLowerCase())
        .toList();
  }

  List<models.Transaction> filterByDateRange(DateTime start, DateTime end) {
    return state.transactions.where((t) {
      return t.createdAt.isAfter(start) && t.createdAt.isBefore(end);
    }).toList();
  }

  List<models.Transaction> getPendingTransactions() {
    return state.transactions.where((t) => !t.isSynced).toList();
  }

  int getPendingCount() {
    return state.transactions.where((t) => !t.isSynced).length;
  }

  Future<void> retrySync(String transactionId) async {
    try {
      final transaction = state.transactions.firstWhere((t) => t.id == transactionId);
      
      await _apiService.checkout(transaction.toJson());
      
      // Mark as synced
      await DatabaseHelper.instance.markTransactionAsSynced(transactionId);
      
      // Reload transactions
      await loadTransactions(forceRefresh: true);
    } catch (e) {
      throw Exception('Gagal sync transaksi: ${e.toString()}');
    }
  }

  /// Void a completed transaction.
  /// Calls backend API first (if online), then marks locally.
  Future<void> voidTransaction(String transactionId, String reason) async {
    final isOnline = _ref.read(connectivityProvider);

    if (isOnline) {
      // Try to void on backend
      await _apiService.voidTransaction(transactionId, reason);
    }

    // Mark locally regardless (optimistic update)
    await DatabaseHelper.instance.markTransactionAsVoid(transactionId, reason);

    // Update state immediately without full reload
    final updated = state.transactions.map((t) {
      if (t.id == transactionId) {
        return t.copyWith(isVoid: true, voidReason: reason);
      }
      return t;
    }).toList();
    
    state = state.copyWith(transactions: updated);
  }

  /// Print receipt for a transaction
  Future<bool> printTransactionReceipt(String transactionId) async {
    try {
      final transaction = state.transactions.firstWhere((t) => t.id == transactionId);
      
      return await BluetoothService.printTransactionReceipt(transaction);
    } catch (e) {
      print('Error printing transaction receipt: $e');
      return false;
    }
  }
}

final transactionsProvider = StateNotifierProvider<TransactionsNotifier, TransactionsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return TransactionsNotifier(apiService, ref);
});
