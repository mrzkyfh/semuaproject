# Flutter Mobile App - Technical Design Document

## 1. EXECUTIVE SUMMARY

### 1.1 Project Overview
Migration dari Next.js web app ke Flutter mobile app dengan **backend-driven architecture**. Semua business logic tetap di Cloudflare Workers, mobile app hanya sebagai UI layer.

### 1.2 Key Principles
- **Backend-Driven**: Logic di backend, bukan di app
- **Offline-First**: App tetap jalan tanpa internet
- **Secure by Default**: Auth + RLS + validation
- **Resilient**: Fallback system untuk error handling

### 1.3 Technology Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Cloudflare Workers (existing - reuse)
- **Database**: Supabase PostgreSQL (existing - reuse)
- **Auth**: Supabase Auth
- **Local Storage**: Hive (NoSQL) + SQLite (relational)
- **State Management**: Riverpod
- **HTTP Client**: Dio with interceptors

---

## 2. HIGH-LEVEL ARCHITECTURE

### 2.1 System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                     FLUTTER MOBILE APP                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │  UI Layer    │  │ State Mgmt   │  │  Services    │    │
│  │  (Widgets)   │◄─┤  (Riverpod)  │◄─┤  (API/Auth)  │    │
│  └──────────────┘  └──────────────┘  └──────┬───────┘    │
│                                              │             │
│  ┌──────────────────────────────────────────▼───────────┐ │
│  │         Local Storage (Offline Cache)                │ │
│  │  ┌──────────────┐         ┌──────────────┐          │ │
│  │  │  Hive (KV)   │         │ SQLite (SQL) │          │ │
│  │  │  - Settings  │         │ - Pending TX │          │ │
│  │  │  - Cache     │         │ - Products   │          │ │
│  │  └──────────────┘         └──────────────┘          │ │
│  └──────────────────────────────────────────────────────┘ │
│                          │                                 │
└──────────────────────────┼─────────────────────────────────┘
                           │
                           │ HTTPS + Auth Token
                           │
┌──────────────────────────▼─────────────────────────────────┐
│              CLOUDFLARE WORKERS (Backend)                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │  API Routes  │  │ Business     │  │  AI Engine   │    │
│  │  (Hono)      │─►│  Logic       │─►│  (Cerebras)  │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
│                          │                                 │
└──────────────────────────┼─────────────────────────────────┘
                           │
                           │ SQL + RLS
                           │
┌──────────────────────────▼─────────────────────────────────┐
│                  SUPABASE (Database + Auth)                │
├─────────────────────────────────────────────────────────────┤
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐    │
│  │  PostgreSQL  │  │  Auth        │  │  Storage     │    │
│  │  + RLS       │  │  (JWT)       │  │  (Images)    │    │
│  └──────────────┘  └──────────────┘  └──────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Data Flow

#### Online Mode (Normal Flow)
```
User Action → Flutter UI → API Call → Cloudflare Workers
                                            ↓
                                      Business Logic
                                            ↓
                                      Supabase DB
                                            ↓
                                      Response ← Flutter UI
                                            ↓
                                      Update Local Cache
```

#### Offline Mode (Sync Flow)
```
User Action → Flutter UI → Save to Local (pending)
                                ↓
                          Mark as "pending"
                                ↓
                          Show in UI (optimistic)

[When Online]
                                ↓
                          Sync Service
                                ↓
                          Send to Backend
                                ↓
                          Update Status (synced)
```

---

## 3. API CONTRACT

### 3.1 Base URL
```
Production: https://omzetai-backend.mrzkyfh.workers.dev
Development: http://localhost:8787
```

### 3.2 Authentication
```dart
// All requests (except login) must include:
Headers: {
  'Authorization': 'Bearer <supabase_jwt_token>',
  'Content-Type': 'application/json'
}
```

### 3.3 API Endpoints

#### 3.3.1 Health Check
```
GET /
Response: {
  "status": "ok",
  "message": "OmzetAi Backend API",
  "version": "1.0.0"
}
```

#### 3.3.2 Products API
```
GET /api/products
Response: {
  "products": [
    {
      "id": "uuid",
      "nama": "string",
      "harga": number,
      "stok": number,
      "stok_minimum": number,
      "kategori": "string",
      "barcode": "string",
      "created_at": "timestamp"
    }
  ]
}

POST /api/products
Request: {
  "nama": "string",
  "harga": number,
  "stok": number,
  "stok_minimum": number,
  "kategori": "string",
  "barcode": "string"
}
Response: {
  "product": { ...product_object }
}

PUT /api/products
Request: {
  "id": "uuid",
  "nama": "string",
  "harga": number,
  "stok": number,
  "stok_minimum": number,
  "kategori": "string",
  "barcode": "string"
}
Response: {
  "product": { ...product_object }
}

DELETE /api/products?id=<uuid>
Response: {
  "success": true
}
```

#### 3.3.3 Dashboard API
```
GET /api/dashboard
Response: {
  "omset_hari_ini": number,
  "transaksi_hari_ini": number,
  "rata_rata_transaksi": number,
  "metode_bayar_terbanyak": "string",
  "stok_rendah": [...products],
  "produk_terlaris": [...products],
  "transactions": [...transactions],
  "salesChart": [
    { "tanggal": "string", "omset": number }
  ]
}
```

#### 3.3.4 Reports API
```
GET /api/reports?range=<today|week|month>
Response: {
  "total_omset": number,
  "total_transaksi": number,
  "rata_rata": number,
  "metode_terbanyak": "string",
  "produk_terlaris": [...products],
  "sales_chart": [...chart_data],
  "range": "string"
}
```

#### 3.3.5 Transactions API
```
GET /api/transactions
Response: {
  "transactions": [
    {
      "id": "uuid",
      "total": number,
      "metode_bayar": "tunai|qris|transfer",
      "status": "paid|draft|void",
      "created_at": "timestamp"
    }
  ]
}
```

#### 3.3.6 Checkout API
```
POST /api/checkout
Request: {
  "items": [
    {
      "id": "uuid",
      "qty": number,
      "harga": number
    }
  ],
  "total": number,
  "metode_bayar": "tunai|qris|transfer"
}
Response: {
  "transaction": {
    "id": "uuid",
    "total": number,
    "status": "paid",
    "created_at": "timestamp"
  }
}
```

#### 3.3.7 AI Insights API
```
GET /api/ai-insights
Response: {
  "success": true,
  "data": {
    "omset": { ... },
    "trend": { ... },
    "transactions": { ... },
    "products": { ... }
  },
  "recommendations": "string (markdown formatted)",
  "timestamp": "timestamp"
}
```

#### 3.3.8 AI Chat API
```
POST /api/ai-chat
Request: {
  "message": "string"
}
Response: {
  "success": true,
  "answer": "string (markdown formatted)",
  "data": { ...business_data },
  "mode": "ai|fallback"
}
```

---

## 4. DATA MODELS

### 4.1 Local Storage Schema (SQLite)

```sql
-- Pending Transactions (offline queue)
CREATE TABLE pending_transactions (
  id TEXT PRIMARY KEY,
  items TEXT NOT NULL,  -- JSON array
  total REAL NOT NULL,
  metode_bayar TEXT NOT NULL,
  status TEXT DEFAULT 'pending',  -- pending|syncing|synced|failed
  created_at INTEGER NOT NULL,
  synced_at INTEGER,
  error_message TEXT
);

-- Products Cache
CREATE TABLE products_cache (
  id TEXT PRIMARY KEY,
  nama TEXT NOT NULL,
  harga REAL NOT NULL,
  stok INTEGER NOT NULL,
  stok_minimum INTEGER NOT NULL,
  kategori TEXT NOT NULL,
  barcode TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

-- Dashboard Cache
CREATE TABLE dashboard_cache (
  id INTEGER PRIMARY KEY CHECK (id = 1),  -- Single row
  data TEXT NOT NULL,  -- JSON
  updated_at INTEGER NOT NULL
);
```

### 4.2 Hive Boxes (Key-Value Storage)

```dart
// Settings Box
class AppSettings {
  String theme;  // 'light' | 'dark'
  String language;  // 'id' | 'en'
  bool offlineMode;
  DateTime lastSync;
}

// Auth Box
class AuthData {
  String accessToken;
  String refreshToken;
  String userId;
  DateTime expiresAt;
}

// Cart Box (temporary)
class CartItem {
  String productId;
  String nama;
  double harga;
  int qty;
  double subtotal;
}
```

---

## 5. OFFLINE SYNC STRATEGY

### 5.1 Sync Flow Diagram

```
[App Starts]
     ↓
Check Network
     ↓
  Online? ──No──► Load from Cache
     │                    ↓
    Yes              Show UI (cached)
     ↓                    ↓
Load from API        Background Sync
     ↓                    ↓
Update Cache         Retry Pending TX
     ↓
Show UI (fresh)
```

### 5.2 Sync Rules

#### Products
- **Cache Duration**: 5 minutes
- **Sync Strategy**: Background refresh
- **Offline Behavior**: Show cached data

#### Transactions
- **Pending Queue**: SQLite table
- **Sync Strategy**: FIFO (First In First Out)
- **Retry Logic**: Exponential backoff (1s, 2s, 4s, 8s, 16s)
- **Max Retries**: 5 attempts
- **Failure Handling**: Mark as failed, show in UI

#### Dashboard
- **Cache Duration**: 1 minute
- **Sync Strategy**: Pull-to-refresh
- **Offline Behavior**: Show cached data with timestamp

### 5.3 Conflict Resolution

```dart
// Optimistic UI Update
1. User creates transaction offline
2. Save to pending_transactions (status: pending)
3. Show in UI immediately (optimistic)
4. When online, sync to backend
5. If success: Update status to 'synced'
6. If failed: Update status to 'failed', show error

// Stock Conflict
1. User tries to checkout offline
2. Check local cache for stock
3. If stock available locally, allow
4. When syncing, backend validates stock
5. If stock insufficient, mark as failed
6. Notify user to retry
```

---

## 6. SECURITY MODEL

### 6.1 Authentication Flow

```
[Login Screen]
     ↓
Enter email + password
     ↓
Supabase Auth (signInWithPassword)
     ↓
Get JWT Token
     ↓
Store in Hive (encrypted)
     ↓
Navigate to Dashboard
```

### 6.2 Token Management

```dart
// Dio Interceptor for Auth
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = AuthService.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
  
  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired, refresh or logout
      AuthService.refreshToken();
    }
    handler.next(err);
  }
}
```

### 6.3 Row Level Security (RLS)

**Supabase RLS policies already configured:**
- Anonymous can read products (for demo)
- Authenticated users can CRUD products
- Authenticated users can create transactions
- Authenticated users can read their own transactions

**Mobile app must:**
- Always send auth token
- Handle 401 errors (token expired)
- Handle 403 errors (permission denied)

### 6.4 API Key Security

```dart
// ❌ NEVER DO THIS
const apiKey = 'secret_key_here';

// ✅ DO THIS
// API keys stored in backend environment variables
// Mobile app only sends auth token
// Backend validates token and uses its own API keys
```

---

## 7. ERROR HANDLING & FALLBACK

### 7.1 Error Types

```dart
enum ErrorType {
  network,      // No internet connection
  timeout,      // Request timeout
  server,       // 5xx errors
  auth,         // 401/403 errors
  validation,   // 400 errors
  unknown       // Other errors
}
```

### 7.2 Fallback Strategy

#### AI Chat Fallback
```dart
try {
  final response = await api.post('/api/ai-chat', data: {'message': message});
  return response.data['answer'];
} catch (e) {
  // Fallback to template responses
  return TemplateResponses.getResponse(message);
}
```

#### Dashboard Fallback
```dart
try {
  final response = await api.get('/api/dashboard');
  await cache.save(response.data);
  return response.data;
} catch (e) {
  // Show cached data
  final cached = await cache.load();
  if (cached != null) {
    return cached;
  }
  // Show empty state
  return DashboardData.empty();
}
```

### 7.3 User Feedback

```dart
// Network Error
showSnackBar('Tidak ada koneksi internet. Data dari cache.');

// Sync Error
showSnackBar('Gagal menyinkronkan transaksi. Akan dicoba lagi.');

// AI Error
showSnackBar('AI sedang sibuk. Menggunakan rekomendasi template.');
```

---

## 8. STATE MANAGEMENT

### 8.1 Riverpod Architecture

```dart
// Providers Structure
lib/
├── providers/
│   ├── auth_provider.dart          // Auth state
│   ├── products_provider.dart      // Products list
│   ├── cart_provider.dart          // Shopping cart
│   ├── dashboard_provider.dart     // Dashboard data
│   ├── transactions_provider.dart  // Transaction history
│   ├── sync_provider.dart          // Sync status
│   └── settings_provider.dart      // App settings
```

### 8.2 Provider Examples

```dart
// Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});

class AuthState {
  final bool isAuthenticated;
  final User? user;
  final bool isLoading;
  
  AuthState({
    required this.isAuthenticated,
    this.user,
    this.isLoading = false,
  });
}

// Products Provider with Cache
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final api = ref.read(apiServiceProvider);
  final cache = ref.read(cacheServiceProvider);
  
  try {
    final products = await api.getProducts();
    await cache.saveProducts(products);
    return products;
  } catch (e) {
    // Fallback to cache
    return await cache.getProducts();
  }
});

// Cart Provider
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});
```

---

## 9. UI/UX FLOW

### 9.1 Screen Navigation

```
[Splash Screen]
     ↓
Check Auth
     ↓
  Authenticated? ──No──► [Login Screen]
     │                         ↓
    Yes                   Login Success
     │                         ↓
     └─────────────────────────┘
                 ↓
          [Dashboard]
                 ↓
     ┌───────────┼───────────┐
     │           │           │
  [Kasir]   [Produk]   [Laporan]
     │           │           │
     └───────────┼───────────┘
                 ↓
          [AI Assistant]
                 ↓
          [Pengaturan]
```

### 9.2 Screen Specifications

#### Dashboard Screen
- **Purpose**: Overview bisnis hari ini
- **Components**:
  - Metric cards (omset, transaksi, stok rendah)
  - Sales chart (7 days)
  - Top products table
  - Pull-to-refresh
- **Offline**: Show cached data with timestamp

#### Kasir Screen
- **Purpose**: POS untuk transaksi
- **Components**:
  - Product grid with search
  - Category filter
  - Shopping cart (right panel/bottom sheet)
  - Checkout button
- **Offline**: Allow transactions, queue for sync

#### Produk Screen
- **Purpose**: Manage products
- **Components**:
  - Product list with search
  - Add/Edit/Delete actions
  - Stock indicator
  - Barcode scanner
- **Offline**: Cache changes, sync later

#### Riwayat Screen
- **Purpose**: Transaction history
- **Components**:
  - Transaction list
  - Date filter
  - Transaction details
  - Sync status indicator
- **Offline**: Show synced + pending transactions

#### Laporan Screen
- **Purpose**: Business reports
- **Components**:
  - Date range selector
  - Summary metrics
  - Charts
  - Export button
- **Offline**: Show cached reports

#### AI Assistant Screen
- **Purpose**: Chat with AI
- **Components**:
  - Chat messages
  - Input field
  - Quick prompts
  - Insights panel
- **Offline**: Show error, suggest offline mode

#### Pengaturan Screen
- **Purpose**: App settings
- **Components**:
  - Profile info
  - Theme toggle
  - Sync settings
  - Logout button
- **Offline**: All settings work offline

---

## 10. FLUTTER PROJECT STRUCTURE

```
flutter_app/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   │
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_constants.dart
│   │   │   ├── app_constants.dart
│   │   │   └── storage_constants.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   └── colors.dart
│   │   ├── utils/
│   │   │   ├── currency_formatter.dart
│   │   │   ├── date_formatter.dart
│   │   │   └── validators.dart
│   │   └── errors/
│   │       ├── exceptions.dart
│   │       └── failures.dart
│   │
│   ├── data/
│   │   ├── models/
│   │   │   ├── product.dart
│   │   │   ├── transaction.dart
│   │   │   ├── cart_item.dart
│   │   │   └── dashboard_data.dart
│   │   ├── repositories/
│   │   │   ├── product_repository.dart
│   │   │   ├── transaction_repository.dart
│   │   │   └── auth_repository.dart
│   │   ├── datasources/
│   │   │   ├── remote/
│   │   │   │   ├── api_service.dart
│   │   │   │   └── auth_service.dart
│   │   │   └── local/
│   │   │       ├── hive_service.dart
│   │   │       └── sqlite_service.dart
│   │   └── sync/
│   │       ├── sync_service.dart
│   │       └── sync_queue.dart
│   │
│   ├── domain/
│   │   ├── entities/
│   │   └── usecases/
│   │
│   ├── presentation/
│   │   ├── providers/
│   │   │   ├── auth_provider.dart
│   │   │   ├── products_provider.dart
│   │   │   ├── cart_provider.dart
│   │   │   └── sync_provider.dart
│   │   ├── screens/
│   │   │   ├── splash/
│   │   │   ├── login/
│   │   │   ├── dashboard/
│   │   │   ├── kasir/
│   │   │   ├── produk/
│   │   │   ├── riwayat/
│   │   │   ├── laporan/
│   │   │   ├── ai_assistant/
│   │   │   └── pengaturan/
│   │   └── widgets/
│   │       ├── common/
│   │       ├── product_card.dart
│   │       ├── cart_panel.dart
│   │       └── sync_indicator.dart
│   │
│   └── routes/
│       └── app_router.dart
│
├── assets/
│   ├── images/
│   └── fonts/
│
├── test/
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── pubspec.yaml
└── README.md
```

---

## 11. DEPENDENCIES

### 11.1 Core Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_riverpod: ^2.4.0
  riverpod_annotation: ^2.3.0
  
  # HTTP & API
  dio: ^5.4.0
  retrofit: ^4.0.0
  
  # Local Storage
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  sqflite: ^2.3.0
  path_provider: ^2.1.1
  
  # Auth
  supabase_flutter: ^2.0.0
  
  # UI
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  
  # Utils
  intl: ^0.18.1
  uuid: ^4.2.1
  connectivity_plus: ^5.0.2
  
  # Barcode
  mobile_scanner: ^3.5.5

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  build_runner: ^2.4.7
  riverpod_generator: ^2.3.0
  retrofit_generator: ^8.0.0
  hive_generator: ^2.0.1
```

---

## 12. IMPLEMENTATION PHASES

### Phase 1: Foundation (Week 1)
- [ ] Setup Flutter project structure
- [ ] Configure dependencies
- [ ] Setup Riverpod providers
- [ ] Implement API service with Dio
- [ ] Implement local storage (Hive + SQLite)
- [ ] Implement auth flow

### Phase 2: Core Features (Week 2)
- [ ] Dashboard screen
- [ ] Kasir screen with cart
- [ ] Product management screen
- [ ] Transaction history screen
- [ ] Offline sync service

### Phase 3: Advanced Features (Week 3)
- [ ] Reports screen
- [ ] AI Assistant screen
- [ ] Settings screen
- [ ] Barcode scanner
- [ ] Push notifications

### Phase 4: Polish & Testing (Week 4)
- [ ] UI/UX refinement
- [ ] Error handling
- [ ] Unit tests
- [ ] Integration tests
- [ ] Performance optimization

---

## 13. TESTING STRATEGY

### 13.1 Unit Tests
```dart
// Test API service
test('should fetch products from API', () async {
  final api = ApiService();
  final products = await api.getProducts();
  expect(products, isNotEmpty);
});

// Test offline sync
test('should queue transaction when offline', () async {
  final sync = SyncService();
  await sync.queueTransaction(transaction);
  final pending = await sync.getPendingTransactions();
  expect(pending.length, 1);
});
```

### 13.2 Widget Tests
```dart
testWidgets('should display products in grid', (tester) async {
  await tester.pumpWidget(KasirScreen());
  expect(find.byType(ProductCard), findsWidgets);
});
```

### 13.3 Integration Tests
```dart
testWidgets('should complete checkout flow', (tester) async {
  // Add product to cart
  await tester.tap(find.byType(AddButton));
  
  // Open cart
  await tester.tap(find.byIcon(Icons.shopping_cart));
  
  // Checkout
  await tester.tap(find.text('Checkout'));
  
  // Verify success
  expect(find.text('Transaksi Berhasil'), findsOneWidget);
});
```

---

## 14. PERFORMANCE CONSIDERATIONS

### 14.1 Optimization Strategies
- **Lazy Loading**: Load products on demand
- **Image Caching**: Cache product images
- **Pagination**: Limit API responses
- **Debouncing**: Search input debounce
- **Memoization**: Cache computed values

### 14.2 Memory Management
- **Dispose Controllers**: Always dispose controllers
- **Clear Cache**: Periodic cache cleanup
- **Limit Queue**: Max 100 pending transactions

---

## 15. DEPLOYMENT

### 15.1 Build Configuration

```yaml
# Android
android/app/build.gradle:
  minSdkVersion: 21
  targetSdkVersion: 34
  versionCode: 1
  versionName: "1.0.0"

# iOS
ios/Runner/Info.plist:
  CFBundleShortVersionString: 1.0.0
  CFBundleVersion: 1
```

### 15.2 Release Checklist
- [ ] Update version number
- [ ] Test on real devices
- [ ] Test offline mode
- [ ] Test sync functionality
- [ ] Generate release builds
- [ ] Upload to Play Store / App Store

---

## 16. MONITORING & ANALYTICS

### 16.1 Crash Reporting
```dart
// Firebase Crashlytics
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
```

### 16.2 Analytics Events
- `screen_view`: Track screen navigation
- `transaction_completed`: Track successful transactions
- `sync_completed`: Track sync operations
- `error_occurred`: Track errors

---

## 17. FUTURE ENHANCEMENTS

### 17.1 Planned Features
- [ ] Multi-store support
- [ ] Employee management
- [ ] Inventory forecasting
- [ ] Customer loyalty program
- [ ] WhatsApp integration
- [ ] Receipt printer support

### 17.2 Technical Improvements
- [ ] GraphQL API
- [ ] Real-time sync (WebSocket)
- [ ] Biometric auth
- [ ] Dark mode
- [ ] Localization (i18n)

---

## 18. CONCLUSION

This design document provides a comprehensive blueprint for migrating the OmzetAi web app to Flutter mobile. The backend-driven architecture ensures easy maintenance, while offline-first approach provides excellent UX even without internet.

**Key Takeaways:**
- ✅ All web features replicated in mobile
- ✅ Backend logic stays in Cloudflare Workers
- ✅ Offline-first with sync capability
- ✅ Secure with Supabase Auth + RLS
- ✅ Resilient with fallback systems
- ✅ Scalable architecture

**Next Steps:**
1. Review and approve this design
2. Create requirements document
3. Break down into implementation tasks
4. Start Phase 1 development

---

**Document Version**: 1.0.0  
**Last Updated**: 2026-05-02  
**Author**: OmzetAi Development Team
