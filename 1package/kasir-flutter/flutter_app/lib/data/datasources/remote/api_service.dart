import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../presentation/providers/auth_provider.dart';

import '../../../core/constants/api_constants.dart';
import '../../models/product.dart';
import '../../models/dashboard_data.dart';
import '../../models/transaction.dart' as models;
import '../../models/expense.dart';

class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  // ── Products ──────────────────────────────────────────────────────────────

  Future<List<Product>> getProducts() async {
    final response = await _dio.get(ApiConstants.productsEndpoint);
    final List<dynamic> data = response.data['products'];
    return data.map((json) => Product.fromJson(json)).toList();
  }

  Future<Product> createProduct(Map<String, dynamic> data) async {
    final response = await _dio.post(
      ApiConstants.productsEndpoint,
      data: data,
    );
    return Product.fromJson(response.data['product']);
  }

  Future<Product> updateProduct(String id, Map<String, dynamic> data) async {
    final response = await _dio.put(
      ApiConstants.productsEndpoint,
      data: {...data, 'id': id},
    );
    return Product.fromJson(response.data['product']);
  }

  Future<void> deleteProduct(String id) async {
    await _dio.delete(
      ApiConstants.productsEndpoint,
      queryParameters: {'id': id},
    );
  }

  // ── Dashboard ─────────────────────────────────────────────────────────────

  Future<DashboardData> getDashboard() async {
    final response = await _dio.get(ApiConstants.dashboardEndpoint);
    return DashboardData.fromJson(response.data);
  }

  // ── Reports ───────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getReports(String range) async {
    final response = await _dio.get(
      ApiConstants.reportsEndpoint,
      queryParameters: {'range': range},
    );
    return response.data;
  }

  // ── Transactions ──────────────────────────────────────────────────────────

  Future<List<models.Transaction>> getTransactions() async {
    final response = await _dio.get(ApiConstants.transactionsEndpoint);
    final List<dynamic> data = response.data['transactions'] ?? [];
    return data.map((json) => models.Transaction.fromJson(json)).toList();
  }

  Future<models.Transaction> checkout(Map<String, dynamic> data) async {
    final response = await _dio.post(
      ApiConstants.checkoutEndpoint,
      data: data,
    );
    return models.Transaction.fromJson(response.data['transaction']);
  }

  /// Void a completed transaction on the backend.
  /// Backend marks the transaction as void and reverses stock/revenue.
  Future<void> voidTransaction(String id, String reason) async {
    await _dio.patch(
      '${ApiConstants.transactionsEndpoint}/$id/void',
      data: {'reason': reason},
    );
  }

  // ── AI ────────────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getAiInsights() async {
    final response = await _dio.get(ApiConstants.aiInsightsEndpoint);
    return response.data;
  }

  Future<Map<String, dynamic>> chatWithAI({
    required String message,
    String? context,
  }) async {
    final response = await _dio.post(
      ApiConstants.aiChatEndpoint,
      data: {
        'message': message,
        if (context != null) 'context': context,
      },
    );
    return response.data;
  }

  // ── Expenses ──────────────────────────────────────────────────────────────

  Future<List<Expense>> getExpenses() async {
    final response = await _dio.get(ApiConstants.expensesEndpoint);
    final List<dynamic> data = response.data is List 
        ? response.data 
        : response.data['expenses'] ?? [];
    return data.map((json) => Expense.fromJson(json)).toList();
  }

  Future<Expense> createExpense(Map<String, dynamic> data) async {
    final response = await _dio.post(
      ApiConstants.expensesEndpoint,
      data: data,
    );
    return Expense.fromJson(response.data['expense']);
  }

  Future<Expense> updateExpense(String id, Map<String, dynamic> data) async {
    final response = await _dio.put(
      '${ApiConstants.expensesEndpoint}/$id',
      data: data,
    );
    return Expense.fromJson(response.data['expense']);
  }

  Future<void> deleteExpense(String id) async {
    await _dio.delete('${ApiConstants.expensesEndpoint}/$id');
  }
}

// ── Dio Provider ──────────────────────────────────────────────────────────────

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: ApiConstants.connectTimeout,
      receiveTimeout: ApiConstants.receiveTimeout,
      // sendTimeout cannot be used without a request body on Web
      sendTimeout: kIsWeb ? null : ApiConstants.sendTimeout,
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  dio.interceptors.add(LoggingInterceptor());
  dio.interceptors.add(RetryInterceptor(dio));
  dio.interceptors.add(AuthInterceptor(ref));

  return dio;
});

// ── Auth Interceptor ──────────────────────────────────────────────────────────

class AuthInterceptor extends Interceptor {
  final Ref _ref;

  AuthInterceptor(this._ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _ref.read(authProvider.notifier).getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

// ── API Service Provider ──────────────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiService(dio);
});

// ── Logging Interceptor ───────────────────────────────────────────────────────

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    print('REQUEST[${options.method}] => PATH: ${options.path}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    print('ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    handler.next(err);
  }
}

// ── Retry Interceptor ─────────────────────────────────────────────────────────

class RetryInterceptor extends Interceptor {
  final Dio dio;

  RetryInterceptor(this.dio);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      try {
        await Future.delayed(ApiConstants.retryDelay);
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }
    return handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout;
  }
}
