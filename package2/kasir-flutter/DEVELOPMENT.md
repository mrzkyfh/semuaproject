# Development Guide - OmzetAI Mobile

Panduan lengkap untuk development OmzetAI Mobile App.

## 🚀 Quick Start

### 1. Setup Environment

**Install Flutter:**
```bash
# macOS
brew install flutter

# Or download from: https://flutter.dev/docs/get-started/install
```

**Verify installation:**
```bash
flutter doctor
```

### 2. Clone & Setup

```bash
cd OmzetAi-Mobile/flutter_app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### 3. Run Development Server

**Web (recommended for quick testing):**
```bash
flutter run -d chrome
```

**Hot Reload:**
- Press `r` in terminal for hot reload
- Press `R` for hot restart
- Press `q` to quit

## 🏗️ Project Architecture

### State Management (Riverpod)

**Provider Types:**
- `StateNotifierProvider` - For mutable state
- `Provider` - For immutable dependencies
- `FutureProvider` - For async data
- `StreamProvider` - For streams

**Example:**
```dart
// Define state
class ProductsState {
  final List<Product> products;
  final bool isLoading;
  
  ProductsState({required this.products, required this.isLoading});
}

// Define notifier
class ProductsNotifier extends StateNotifier<ProductsState> {
  ProductsNotifier() : super(ProductsState(products: [], isLoading: false));
  
  Future<void> loadProducts() async {
    state = ProductsState(products: state.products, isLoading: true);
    // Load data...
  }
}

// Create provider
final productsProvider = StateNotifierProvider<ProductsNotifier, ProductsState>(
  (ref) => ProductsNotifier()
);

// Use in widget
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(productsProvider);
    return Text('Products: ${productsState.products.length}');
  }
}
```

### Local Storage

**Hive (Key-Value):**
```dart
// Save
await HiveService.saveToken('my-token');

// Get
final token = HiveService.getToken();

// Delete
await HiveService.clearAuth();
```

**SQLite (Relational):**
```dart
// Insert
await DatabaseHelper.instance.insertPendingTransaction(transaction);

// Query
final transactions = await DatabaseHelper.instance.getPendingTransactions();

// Delete
await DatabaseHelper.instance.deletePendingTransaction(id);
```

### API Integration

**Making API Calls:**
```dart
// Get products
final products = await ref.read(apiServiceProvider).getProducts();

// Create product
final product = await ref.read(apiServiceProvider).createProduct({
  'nama': 'Product Name',
  'harga': 10000,
  'stok': 100,
});

// With error handling
try {
  final products = await apiService.getProducts();
} catch (e) {
  print('Error: $e');
}
```

### Offline Support

**Check connectivity:**
```dart
final isOnline = ref.watch(connectivityProvider);

if (isOnline) {
  // Fetch from API
} else {
  // Load from cache
}
```

**Sync queue:**
```dart
// Add to sync queue
await DatabaseHelper.instance.addToSyncQueue(
  action: 'create',
  entityType: 'product',
  entityId: productId,
  data: productData,
);

// Process sync queue
final syncService = ref.read(syncServiceProvider);
final result = await syncService.syncAll();
```

## 🎨 UI Development

### Theme

**Using theme colors:**
```dart
// Primary color
color: Theme.of(context).colorScheme.primary

// Custom colors
color: AppColors.primary
color: AppColors.success
color: AppColors.error
```

### Responsive Design

**Screen size:**
```dart
final width = MediaQuery.of(context).size.width;
final height = MediaQuery.of(context).size.height;

// Responsive layout
if (width > 600) {
  // Tablet/Desktop layout
} else {
  // Mobile layout
}
```

### Common Widgets

**Loading indicator:**
```dart
if (isLoading) {
  return const Center(child: CircularProgressIndicator());
}
```

**Error message:**
```dart
if (error != null) {
  return Center(child: Text('Error: $error'));
}
```

**Empty state:**
```dart
if (items.isEmpty) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inbox, size: 64, color: Colors.grey),
        SizedBox(height: 16),
        Text('No items found'),
      ],
    ),
  );
}
```

## 🧪 Testing

### Unit Tests

**Create test file:**
```dart
// test/models/product_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:omzetai_mobile/data/models/product.dart';

void main() {
  group('Product Model', () {
    test('should create product from JSON', () {
      final json = {
        'id': '1',
        'nama': 'Test Product',
        'harga': 10000,
        'stok': 100,
      };
      
      final product = Product.fromJson(json);
      
      expect(product.id, '1');
      expect(product.nama, 'Test Product');
      expect(product.harga, 10000);
    });
  });
}
```

**Run tests:**
```bash
flutter test
flutter test test/models/product_test.dart
```

### Widget Tests

```dart
// test/widgets/product_card_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('ProductCard displays product info', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProductCard(product: testProduct),
      ),
    );
    
    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('Rp 10.000'), findsOneWidget);
  });
}
```

### Integration Tests

```dart
// integration_test/app_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('Login flow', (tester) async {
    await tester.pumpWidget(MyApp());
    
    // Enter email
    await tester.enterText(find.byKey(Key('email')), 'test@example.com');
    
    // Enter password
    await tester.enterText(find.byKey(Key('password')), 'password');
    
    // Tap login button
    await tester.tap(find.byKey(Key('login-button')));
    await tester.pumpAndSettle();
    
    // Verify navigation to dashboard
    expect(find.text('Dashboard'), findsOneWidget);
  });
}
```

## 🐛 Debugging

### Flutter DevTools

**Open DevTools:**
```bash
flutter run -d chrome
# Then open the DevTools URL shown in console
```

**Features:**
- Widget Inspector - Inspect widget tree
- Performance - Profile app performance
- Network - Monitor API calls
- Logging - View console logs

### Common Issues

**1. Hive box not found:**
```dart
// Solution: Initialize Hive first
await HiveService.init();
```

**2. Provider not found:**
```dart
// Solution: Wrap app with ProviderScope
runApp(
  ProviderScope(
    child: MyApp(),
  ),
);
```

**3. CORS error:**
```javascript
// Solution: Update backend CORS
app.use('/*', cors({
  origin: (origin) => {
    if (origin && origin.startsWith('http://localhost:')) {
      return origin;
    }
    return 'https://your-domain.com';
  },
}));
```

## 📦 Code Generation

### Generate Hive Adapters

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Generate JSON Serialization

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Watch for changes

```bash
dart run build_runner watch
```

## 🚢 Deployment

### Android

**1. Configure signing:**
```bash
# Create keystore
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Add to android/key.properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=<path-to-keystore>
```

**2. Build:**
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS

**1. Configure signing in Xcode**

**2. Build:**
```bash
flutter build ios --release
```

### Web

**1. Build:**
```bash
flutter build web --release
```

**2. Deploy to Cloudflare Pages:**
```bash
cd build/web
npx wrangler pages deploy . --project-name=omzetai-mobile
```

## 📝 Code Style

### Naming Conventions

- **Files**: `snake_case.dart`
- **Classes**: `PascalCase`
- **Variables**: `camelCase`
- **Constants**: `camelCase` or `SCREAMING_SNAKE_CASE`
- **Private**: `_leadingUnderscore`

### Code Organization

```dart
// 1. Imports
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 2. Constants
const kDefaultPadding = 16.0;

// 3. Classes
class MyWidget extends ConsumerWidget {
  // 3.1 Fields
  final String title;
  
  // 3.2 Constructor
  const MyWidget({super.key, required this.title});
  
  // 3.3 Build method
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container();
  }
  
  // 3.4 Private methods
  void _handleTap() {}
}
```

### Comments

```dart
/// Documentation comment for public API
/// 
/// Example:
/// ```dart
/// final product = Product(name: 'Test');
/// ```
class Product {
  // Implementation comment
  final String name;
}
```

## 🔧 Useful Commands

```bash
# Clean build
flutter clean

# Get dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade

# Analyze code
flutter analyze

# Format code
dart format .

# Check outdated packages
flutter pub outdated

# Run specific test
flutter test test/models/product_test.dart

# Build for all platforms
flutter build apk
flutter build ios
flutter build web
flutter build macos
```

## 📚 Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Hive Documentation](https://docs.hivedb.dev)
- [Supabase Documentation](https://supabase.com/docs)

---

**Happy Coding! 🚀**
