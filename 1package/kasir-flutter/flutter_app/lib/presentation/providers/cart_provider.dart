import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/cart_item.dart';
import '../../data/models/product.dart';
import '../../data/local/hive_service.dart';

class CartState {
  final List<CartItem> items;
  final double total;
  final int itemCount;

  CartState({
    required this.items,
    required this.total,
    required this.itemCount,
  });

  CartState copyWith({
    List<CartItem>? items,
    double? total,
    int? itemCount,
  }) {
    return CartState(
      items: items ?? this.items,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(CartState(items: [], total: 0, itemCount: 0)) {
    _loadCart();
  }

  void _loadCart() {
    final items = HiveService.getCartItems();
    final total = _calculateTotal(items);
    final itemCount = _calculateItemCount(items);

    state = CartState(
      items: items,
      total: total,
      itemCount: itemCount,
    );
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    final existingItem = state.items.firstWhere(
      (item) => item.product.id == product.id,
      orElse: () => CartItem(product: product, quantity: 0),
    );

    final newQuantity = existingItem.quantity + quantity;

    // Check stock
    if (newQuantity > product.stok) {
      throw Exception('Stok tidak mencukupi');
    }

    final newItem = CartItem(
      product: product,
      quantity: newQuantity,
    );

    await HiveService.addToCart(newItem);
    _loadCart();
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }

    final item = state.items.firstWhere(
      (item) => item.product.id == productId,
    );

    // Check stock
    if (quantity > item.product.stok) {
      throw Exception('Stok tidak mencukupi');
    }

    final updatedItem = item.copyWith(quantity: quantity);
    await HiveService.addToCart(updatedItem);
    _loadCart();
  }

  Future<void> incrementQuantity(String productId) async {
    try {
      final item = state.items.firstWhere(
        (item) => item.product.id == productId,
      );
      await updateQuantity(productId, item.quantity + 1);
    } catch (e) {
      // Item not in cart, ignore or log
    }
  }

  Future<void> decrementQuantity(String productId) async {
    try {
      final item = state.items.firstWhere(
        (item) => item.product.id == productId,
      );
      await updateQuantity(productId, item.quantity - 1);
    } catch (e) {
      // Item not in cart, ignore or log
    }
  }

  Future<void> removeFromCart(String productId) async {
    await HiveService.removeFromCart(productId);
    _loadCart();
  }

  Future<void> clearCart() async {
    await HiveService.clearCart();
    state = CartState(items: [], total: 0, itemCount: 0);
  }

  double _calculateTotal(List<CartItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  int _calculateItemCount(List<CartItem> items) {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  CartItem? getItem(String productId) {
    try {
      return state.items.firstWhere(
        (item) => item.product.id == productId,
      );
    } catch (e) {
      return null;
    }
  }

  bool hasItem(String productId) {
    return state.items.any((item) => item.product.id == productId);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier();
});
