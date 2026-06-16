import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/models/transaction.dart' as models;
import 'transactions_provider.dart';

class ReportsData {
  final double totalRevenue;
  final double totalExpenses;
  final double netProfit;
  final int totalTransactions;
  final double averageTransaction;
  final List<TopProduct> topProducts;
  final Map<String, PaymentMethodData> paymentMethods;
  final List<DailySales> dailySales;

  ReportsData({
    required this.totalRevenue,
    this.totalExpenses = 0,
    this.netProfit = 0,
    required this.totalTransactions,
    required this.averageTransaction,
    required this.topProducts,
    required this.paymentMethods,
    required this.dailySales,
  });
}

class TopProduct {
  final String name;
  final int quantity;
  final double revenue;

  TopProduct({
    required this.name,
    required this.quantity,
    required this.revenue,
  });
}

class PaymentMethodData {
  final String method;
  final int count;
  final double amount;

  PaymentMethodData({
    required this.method,
    required this.count,
    required this.amount,
  });
}

class DailySales {
  final DateTime date;
  final double amount;
  final int count;

  DailySales({
    required this.date,
    required this.amount,
    required this.count,
  });
}

class ReportsState {
  final ReportsData? data;
  final bool isLoading;
  final String? error;

  ReportsState({
    this.data,
    this.isLoading = false,
    this.error,
  });

  ReportsState copyWith({
    ReportsData? data,
    bool? isLoading,
    String? error,
  }) {
    return ReportsState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ReportsNotifier extends StateNotifier<ReportsState> {
  final ApiService _apiService;
  final Ref _ref;

  ReportsNotifier(this._apiService, this._ref) : super(ReportsState());

  Future<void> loadReports({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Determine range string for API
      final now = DateTime.now();
      String range = 'today';
      final diff = now.difference(startDate).inDays;
      if (diff <= 1) {
        range = 'today';
      } else if (diff <= 8) {
        range = 'week';
      } else {
        range = 'month';
      }

      // Call API directly
      final response = await _apiService.getReports(range);

      // { total_omset, total_pengeluaran, omset_bersih, total_transaksi, rata_rata, metode_terbanyak, produk_terlaris, sales_chart }
      final totalRevenue = (response['total_omset'] as num?)?.toDouble() ?? 0.0;
      final totalExpenses = (response['total_pengeluaran'] as num?)?.toDouble() ?? 0.0;
      final netProfit = (response['omset_bersih'] as num?)?.toDouble() ?? 0.0;
      final totalTransactions = (response['total_transaksi'] as num?)?.toInt() ?? 0;
      final averageTransaction = (response['rata_rata'] as num?)?.toDouble() ?? 0.0;

      // Parse produk_terlaris: [{nama, qty, total}]
      final List<TopProduct> topProducts = [];
      final rawProducts = response['produk_terlaris'];
      if (rawProducts is List) {
        for (final item in rawProducts) {
          topProducts.add(TopProduct(
            name: item['nama']?.toString() ?? '',
            quantity: (item['qty'] as num?)?.toInt() ?? 0,
            revenue: (item['total'] as num?)?.toDouble() ?? 0.0,
          ));
        }
      }

      // Parse sales_chart: [{tanggal, omset}]
      final List<DailySales> dailySales = [];
      final rawChart = response['sales_chart'];
      if (rawChart is List) {
        for (final item in rawChart) {
          dailySales.add(DailySales(
            date: DateTime.now(), // tanggal is a string like "Sen", use now as placeholder
            amount: (item['omset'] as num?)?.toDouble() ?? 0.0,
            count: 1,
          ));
        }
      }

      // Parse payment methods from metode_terbanyak
      final Map<String, PaymentMethodData> paymentMethods = {};
      final metode = response['metode_terbanyak']?.toString() ?? 'tunai';
      paymentMethods[metode] = PaymentMethodData(
        method: metode,
        count: totalTransactions,
        amount: totalRevenue,
      );

      state = state.copyWith(
        data: ReportsData(
          totalRevenue: totalRevenue,
          totalExpenses: totalExpenses,
          netProfit: netProfit,
          totalTransactions: totalTransactions,
          averageTransaction: averageTransaction,
          topProducts: topProducts,
          paymentMethods: paymentMethods,
          dailySales: dailySales,
        ),
        isLoading: false,
      );
    } catch (e) {
      // Fallback: calculate from transactions provider
      try {
        final transactionsState = _ref.read(transactionsProvider);
        final transactions = transactionsState.transactions;
        final filteredTransactions = transactions.where((t) {
          return t.createdAt.isAfter(startDate.subtract(const Duration(days: 1))) &&
              t.createdAt.isBefore(endDate.add(const Duration(days: 1)));
        }).toList();
        final reportsData = _calculateReports(filteredTransactions, startDate, endDate);
        state = state.copyWith(data: reportsData, isLoading: false);
      } catch (_) {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  ReportsData _calculateReports(
    List<models.Transaction> transactions,
    DateTime startDate,
    DateTime endDate,
  ) {
    // Total Revenue
    final totalRevenue = transactions.fold<double>(
      0,
      (sum, t) => sum + t.total,
    );

    // Total Transactions
    final totalTransactions = transactions.length;

    // Average Transaction
    final averageTransaction = totalTransactions > 0
        ? (totalRevenue / totalTransactions).toDouble()
        : 0.0;

    // Top Products
    final productSales = <String, TopProduct>{};
    for (var transaction in transactions) {
      for (var item in transaction.items) {
        if (productSales.containsKey(item.productId)) {
          final existing = productSales[item.productId]!;
          productSales[item.productId] = TopProduct(
            name: item.productName,
            quantity: existing.quantity + item.quantity,
            revenue: existing.revenue + item.subtotal,
          );
        } else {
          productSales[item.productId] = TopProduct(
            name: item.productName,
            quantity: item.quantity,
            revenue: item.subtotal,
          );
        }
      }
    }

    final topProducts = productSales.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    // Payment Methods
    final paymentMethods = <String, PaymentMethodData>{};
    for (var transaction in transactions) {
      final method = transaction.paymentMethod.toLowerCase();
      if (paymentMethods.containsKey(method)) {
        final existing = paymentMethods[method]!;
        paymentMethods[method] = PaymentMethodData(
          method: method,
          count: existing.count + 1,
          amount: existing.amount + transaction.total,
        );
      } else {
        paymentMethods[method] = PaymentMethodData(
          method: method,
          count: 1,
          amount: transaction.total,
        );
      }
    }

    // Daily Sales
    final dailySalesMap = <String, DailySales>{};
    for (var transaction in transactions) {
      final dateKey = DateTime(
        transaction.createdAt.year,
        transaction.createdAt.month,
        transaction.createdAt.day,
      ).toIso8601String();

      if (dailySalesMap.containsKey(dateKey)) {
        final existing = dailySalesMap[dateKey]!;
        dailySalesMap[dateKey] = DailySales(
          date: existing.date,
          amount: existing.amount + transaction.total,
          count: existing.count + 1,
        );
      } else {
        dailySalesMap[dateKey] = DailySales(
          date: DateTime(
            transaction.createdAt.year,
            transaction.createdAt.month,
            transaction.createdAt.day,
          ),
          amount: transaction.total,
          count: 1,
        );
      }
    }

    final dailySales = dailySalesMap.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return ReportsData(
      totalRevenue: totalRevenue,
      totalExpenses: 0, // Fallback doesn't handle expenses yet
      netProfit: totalRevenue,
      totalTransactions: totalTransactions,
      averageTransaction: averageTransaction,
      topProducts: topProducts.take(5).toList(),
      paymentMethods: paymentMethods,
      dailySales: dailySales,
    );
  }
}

final reportsProvider = StateNotifierProvider<ReportsNotifier, ReportsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ReportsNotifier(apiService, ref);
});
