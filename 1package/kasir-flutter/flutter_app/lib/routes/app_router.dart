import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/screens/login_screen_new.dart';
import '../presentation/screens/main_shell.dart';
import '../presentation/screens/checkout_screen.dart';
import '../presentation/screens/barcode_scanner_screen.dart';
import '../presentation/screens/product_form_screen.dart';
import '../presentation/screens/bluetooth_screen.dart';
import '../presentation/providers/auth_provider.dart';
import '../../data/models/product.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = authState.isAuthenticated;
      final isLoggingIn = state.matchedLocation == '/login';

      // Allow overlay routes even when authenticated
      final isOverlay = ['/checkout', '/barcode-scanner', '/produk/add', '/produk/edit']
          .any((r) => state.matchedLocation.startsWith(r));

      if (!isAuthenticated && !isLoggingIn) return '/login';
      if (isAuthenticated && isLoggingIn) return '/app';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/app',
        builder: (context, state) => const MainShell(),
        routes: [
          // Overlay routes - pushed on top of MainShell
          GoRoute(
            path: 'checkout',
            builder: (context, state) => const CheckoutScreen(),
          ),
          GoRoute(
            path: 'barcode-scanner',
            builder: (context, state) => const BarcodeScannerScreen(),
          ),
          GoRoute(
            path: 'bluetooth',
            builder: (context, state) => const BluetoothScreen(),
          ),
          GoRoute(
            path: 'produk/add',
            builder: (context, state) {
              final extra = state.extra as Map<String, dynamic>?;
              return ProductFormScreen(barcode: extra?['barcode']);
            },
          ),
          GoRoute(
            path: 'produk/edit',
            builder: (context, state) {
              final product = state.extra as Product?;
              return ProductFormScreen(product: product);
            },
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const LoginScreen(),
  );
});
