import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/product.dart';
import '../../data/datasources/remote/api_service.dart';
import '../../data/local/database_helper.dart';
import 'connectivity_provider.dart';

class ProductsState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final DateTime? lastUpdated;

  ProductsState({
    required this.products,
    required this.isLoading,
    this.error,
    this.lastUpdated,
  });

  ProductsState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    DateTime? lastUpdated,
  }) {
    return ProductsState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class ProductsNotifier extends StateNotifier<ProductsState> {
  final ApiService _apiService;
  final Ref _ref;

  ProductsNotifier(this._apiService, this._ref)
      : super(ProductsState(products: [], isLoading: false)) {
    loadProducts();
  }

  Future<void> loadProducts({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline || forceRefresh) {
        // Fetch from API
        final products = await _apiService.getProducts();

        // Cache products
        final db = DatabaseHelper.instance;
        await db.clearProductsCache();
        for (final product in products) {
          await db.insertProductCache(product);
        }

        state = ProductsState(
          products: products,
          isLoading: false,
          lastUpdated: DateTime.now(),
        );
      } else {
        // Load from cache
        final db = DatabaseHelper.instance;
        final cachedProducts = await db.getProductsCache();

        state = ProductsState(
          products: cachedProducts,
          isLoading: false,
          lastUpdated: state.lastUpdated,
        );
      }
    } catch (e) {
      // Try to load from cache on error
      try {
        final db = DatabaseHelper.instance;
        final cachedProducts = await db.getProductsCache();

        state = ProductsState(
          products: cachedProducts,
          isLoading: false,
          error: 'Menggunakan data cache: ${e.toString()}',
          lastUpdated: state.lastUpdated,
        );
      } catch (cacheError) {
        state = state.copyWith(
          isLoading: false,
          error: 'Gagal memuat produk: ${e.toString()}',
        );
      }
    }
  }

  Future<void> addProduct(Map<String, dynamic> data) async {
    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline) {
        final product = await _apiService.createProduct(data);

        state = state.copyWith(
          products: [...state.products, product],
        );
      } else {
        // Add to sync queue
        final db = DatabaseHelper.instance;
        await db.addToSyncQueue(
          action: 'create',
          entityType: 'product',
          entityId: data['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
          data: data,
        );

        // Create temporary product
        final tempProduct = Product.fromJson(data);
        state = state.copyWith(
          products: [...state.products, tempProduct],
        );
      }
    } catch (e) {
      state = state.copyWith(error: 'Gagal menambah produk: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline) {
        final product = await _apiService.updateProduct(id, data);

        final updatedProducts = state.products.map((p) {
          return p.id == id ? product : p;
        }).toList();

        state = state.copyWith(products: updatedProducts);
      } else {
        // Add to sync queue
        final db = DatabaseHelper.instance;
        await db.addToSyncQueue(
          action: 'update',
          entityType: 'product',
          entityId: id,
          data: data,
        );

        // Update locally
        final updatedProduct = Product.fromJson({...data, 'id': id});
        final updatedProducts = state.products.map((p) {
          return p.id == id ? updatedProduct : p;
        }).toList();

        state = state.copyWith(products: updatedProducts);
      }
    } catch (e) {
      state = state.copyWith(error: 'Gagal mengupdate produk: ${e.toString()}');
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      final isOnline = _ref.read(connectivityProvider);

      if (isOnline) {
        await _apiService.deleteProduct(id);

        final updatedProducts = state.products.where((p) => p.id != id).toList();
        state = state.copyWith(products: updatedProducts);
      } else {
        // Add to sync queue
        final db = DatabaseHelper.instance;
        await db.addToSyncQueue(
          action: 'delete',
          entityType: 'product',
          entityId: id,
          data: {'id': id},
        );

        // Delete locally
        final updatedProducts = state.products.where((p) => p.id != id).toList();
        state = state.copyWith(products: updatedProducts);
      }
    } catch (e) {
      state = state.copyWith(error: 'Gagal menghapus produk: ${e.toString()}');
      rethrow;
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return state.products;

    final lowerQuery = query.toLowerCase();
    return state.products.where((product) {
      return product.nama.toLowerCase().contains(lowerQuery) ||
          (product.barcode?.toLowerCase().contains(lowerQuery) ?? false) ||
          (product.kategori?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  List<Product> filterByCategory(String category) {
    if (category == 'Semua') return state.products;

    return state.products.where((product) {
      return product.kategori == category;
    }).toList();
  }

  List<String> getCategories() {
    final categories = state.products
        .map((p) => p.kategori)
        .where((c) => c != null)
        .cast<String>()
        .toSet()
        .toList();
    return ['Semua', ...categories];
  }

  Product? getProductById(String id) {
    try {
      return state.products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

final productsProvider =
    StateNotifierProvider<ProductsNotifier, ProductsState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return ProductsNotifier(apiService, ref);
});
