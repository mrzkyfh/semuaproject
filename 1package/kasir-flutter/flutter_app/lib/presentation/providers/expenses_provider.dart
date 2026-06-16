import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/expense.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/local/database_helper.dart';
import 'connectivity_provider.dart';
import 'auth_provider.dart';

class ExpensesState {
  final List<Expense> expenses;
  final bool isLoading;
  final String? error;

  ExpensesState({
    this.expenses = const [],
    this.isLoading = false,
    this.error,
  });

  ExpensesState copyWith({
    List<Expense>? expenses,
    bool? isLoading,
    String? error,
  }) {
    return ExpensesState(
      expenses: expenses ?? this.expenses,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ExpensesNotifier extends StateNotifier<ExpensesState> {
  final ApiService _apiService;
  final Ref _ref;

  ExpensesNotifier(this._apiService, this._ref) : super(ExpensesState());

  Future<void> loadExpenses({bool forceRefresh = false}) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, error: null);

    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline || forceRefresh) {
        try {
          // Always load local data first
          final localExpenses = await DatabaseHelper.instance.getExpenses();
          
          // Try to get API data
          try {
            final apiExpenses = await _apiService.getExpenses();
            
            // Create a map of API expenses by ID
            final apiExpenseMap = <String, Expense>{};
            for (final apiExpense in apiExpenses) {
              apiExpenseMap[apiExpense.id] = apiExpense.copyWith(isSynced: true);
            }
            
            // Merge local and API data
            final mergedExpenses = <Expense>[];
            final processedIds = <String>{};
            
            // Process local expenses
            for (final localExpense in localExpenses) {
              if (apiExpenseMap.containsKey(localExpense.id)) {
                // Use API version (more up-to-date)
                mergedExpenses.add(apiExpenseMap[localExpense.id]!);
                processedIds.add(localExpense.id);
              } else {
                // Local-only expense (not synced yet)
                mergedExpenses.add(localExpense);
                processedIds.add(localExpense.id);
              }
            }
            
            // Add any API expenses not in local
            for (final apiExpense in apiExpenses) {
              if (!processedIds.contains(apiExpense.id)) {
                mergedExpenses.add(apiExpense.copyWith(isSynced: true));
              }
            }
            
            // Sort by date descending
            mergedExpenses.sort((a, b) => b.tanggal.compareTo(a.tanggal));
            
            // Update local cache
            await _clearLocalExpenses();
            for (final e in mergedExpenses) {
              await DatabaseHelper.instance.insertExpense(e);
            }
            
            state = state.copyWith(expenses: mergedExpenses, isLoading: false);
          } catch (apiError) {
            print('API error, using local data: $apiError');
            // Use local data if API fails
            state = state.copyWith(
              expenses: localExpenses,
              isLoading: false,
              error: 'Menampilkan data offline',
            );
          }
        } catch (e) {
          print('Error in loadExpenses: $e');
          await _loadFromLocal();
        }
      } else {
        await _loadFromLocal();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _clearLocalExpenses() async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.delete('expenses');
    } catch (e) {
      print('Error clearing local expenses: $e');
    }
  }

  Future<void> _loadFromLocal() async {
    try {
      final local = await DatabaseHelper.instance.getExpenses();
      // Sort by date descending
      local.sort((a, b) => b.tanggal.compareTo(a.tanggal));
      
      state = state.copyWith(
        expenses: local,
        isLoading: false,
        error: local.isEmpty ? 'Tidak ada data pengeluaran' : 'Menampilkan data offline',
      );
    } catch (e) {
      print('Error loading from local: $e');
      state = state.copyWith(
        expenses: [],
        isLoading: false,
        error: 'Gagal memuat data lokal',
      );
    }
  }

  Future<void> addExpense({
    required String kategori,
    required String deskripsi,
    required double jumlah,
    required DateTime tanggal,
    String? catatan,
  }) async {
    final userId = _ref.read(authProvider).user?.id ?? '';
    final isOnline = _ref.read(connectivityProvider);

    final tempId = const Uuid().v4();
    final expense = Expense(
      id: tempId,
      userId: userId,
      kategori: kategori,
      deskripsi: deskripsi,
      jumlah: jumlah,
      tanggal: tanggal,
      catatan: catatan,
      isSynced: false,
    );

    // Save locally first (offline-first)
    await DatabaseHelper.instance.insertExpense(expense);

    if (isOnline) {
      try {
        // Don't send ID to backend, let it generate UUID
        final expenseData = expense.toJson();
        expenseData.remove('id');
        final synced = await _apiService.createExpense(expenseData);
        
        // Delete local temp record and insert synced one
        await DatabaseHelper.instance.deleteExpense(tempId);
        await DatabaseHelper.instance.insertExpense(synced.copyWith(isSynced: true));
        
        // Update state with synced expense
        final updatedExpenses = state.expenses.where((e) => e.id != tempId).toList();
        final finalExpenses = [synced.copyWith(isSynced: true), ...updatedExpenses];
        finalExpenses.sort((a, b) => b.tanggal.compareTo(a.tanggal));
        
        state = state.copyWith(expenses: finalExpenses);
        return;
      } catch (e) {
        print('Error syncing expense: $e');
        // Continue with local-only approach
      }
    }

    // Add to state for immediate UI update
    final finalExpenses = [expense, ...state.expenses];
    finalExpenses.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    
    state = state.copyWith(expenses: finalExpenses);
  }

  Future<void> updateExpense({
    required String id,
    required String kategori,
    required String deskripsi,
    required double jumlah,
    required DateTime tanggal,
    String? catatan,
  }) async {
    final isOnline = _ref.read(connectivityProvider);
    final existing = state.expenses.firstWhere((e) => e.id == id);

    final updated = existing.copyWith(
      kategori: kategori,
      deskripsi: deskripsi,
      jumlah: jumlah,
      tanggal: tanggal,
      catatan: catatan,
      isSynced: false,
    );

    await DatabaseHelper.instance.updateExpense(updated);

    if (isOnline) {
      try {
        final synced = await _apiService.updateExpense(id, updated.toJson());
        await DatabaseHelper.instance.updateExpense(synced.copyWith(isSynced: true));
        state = state.copyWith(
          expenses: state.expenses
              .map((e) => e.id == id ? synced.copyWith(isSynced: true) : e)
              .toList(),
        );
        return;
      } catch (_) {}
    }

    state = state.copyWith(
      expenses: state.expenses.map((e) => e.id == id ? updated : e).toList(),
    );
  }

  Future<void> deleteExpense(String id) async {
    final isOnline = _ref.read(connectivityProvider);

    // Find expense to delete before removing from state
    Expense? expenseToDelete;
    try {
      expenseToDelete = state.expenses.firstWhere((e) => e.id == id);
    } catch (e) {
      // Expense not found
      return;
    }

    // Remove from state immediately
    final updatedExpenses = state.expenses.where((e) => e.id != id).toList();
    state = state.copyWith(expenses: updatedExpenses);

    // Delete from local database
    await DatabaseHelper.instance.deleteExpense(id);

    // Try to sync with backend
    if (isOnline) {
      try {
        await _apiService.deleteExpense(id);
      } catch (e) {
        print('Error deleting expense from API: $e');
        // Add back to state if API delete failed
        state = state.copyWith(
          expenses: [expenseToDelete, ...updatedExpenses]
        );
      }
    }
  }

  // ── Computed helpers ──────────────────────────────────────────────────────

  double get totalJumlah =>
      state.expenses.fold(0, (sum, e) => sum + e.jumlah);

  double get totalHariIni {
    final now = DateTime.now();
    return state.expenses
        .where((e) =>
            e.tanggal.year == now.year &&
            e.tanggal.month == now.month &&
            e.tanggal.day == now.day)
        .fold(0, (sum, e) => sum + e.jumlah);
  }

  double get totalBulanIni {
    final now = DateTime.now();
    return state.expenses
        .where((e) =>
            e.tanggal.year == now.year && e.tanggal.month == now.month)
        .fold(0, (sum, e) => sum + e.jumlah);
  }

  Map<String, double> get byKategori {
    final map = <String, double>{};
    for (final e in state.expenses) {
      map[e.kategori] = (map[e.kategori] ?? 0) + e.jumlah;
    }
    return map;
  }
}

final expensesProvider =
    StateNotifierProvider<ExpensesNotifier, ExpensesState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ExpensesNotifier(apiService, ref);
});
