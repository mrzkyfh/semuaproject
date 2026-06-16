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
          final expenses = await _apiService.getExpenses();

          // Cache locally
          for (final e in expenses) {
            await DatabaseHelper.instance.insertExpense(e);
          }

          state = state.copyWith(expenses: expenses, isLoading: false);
        } catch (_) {
          await _loadFromLocal();
        }
      } else {
        await _loadFromLocal();
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _loadFromLocal() async {
    final local = await DatabaseHelper.instance.getExpenses();
    state = state.copyWith(
      expenses: local,
      isLoading: false,
      error: 'Menampilkan data offline',
    );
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

    final expense = Expense(
      id: const Uuid().v4(),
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
        final synced = await _apiService.createExpense(expense.toJson());
        await DatabaseHelper.instance.insertExpense(synced.copyWith(isSynced: true));
        state = state.copyWith(
          expenses: [synced.copyWith(isSynced: true), ...state.expenses],
        );
        return;
      } catch (_) {
        // Fall through to local-only
      }
    }

    state = state.copyWith(
      expenses: [expense, ...state.expenses],
    );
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

    await DatabaseHelper.instance.deleteExpense(id);

    if (isOnline) {
      try {
        await _apiService.deleteExpense(id);
      } catch (_) {}
    }

    state = state.copyWith(
      expenses: state.expenses.where((e) => e.id != id).toList(),
    );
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
