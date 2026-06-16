# Changelog

All notable changes to OmzetAI Mobile will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned
- Barcode scanner integration
- Image upload for products
- Receipt printer support
- Multi-store support
- Employee management
- Export reports (PDF/CSV)

## [1.0.0-beta.6] - 2026-05-02

### Added
- **AI Assistant** ✅
  - Complete AI chat interface
  - AIProvider for state management
  - ChatMessage model for persistence
  - Integration with Cerebras API via backend
  - Business context injection (dashboard data)
  - Markdown formatting with flutter_markdown
  - Chat history persistence with Hive
  - 6 quick prompts for common questions
  - Clear chat history functionality
  - Error handling with fallback messages
  - Loading state with typing indicator
  - Message timestamps
  - Auto-scroll to bottom on new messages

### Changed
- Updated ai_assistant_screen.dart with full implementation
- Added flutter_markdown dependency to pubspec.yaml
- Added chat history methods to HiveService
- Added chatWithAI method to ApiService
- Created ChatMessage model
- Created AIProvider with state management

### Technical
- Created AIProvider with StateNotifier
- ChatMessage model with JSON serialization
- Hive persistence for chat history
- Markdown rendering for AI responses
- Business context building from dashboard data
- Error handling with user-friendly messages
- Quick prompts with lightbulb icons

## [1.0.0-beta.5] - 2026-05-02

### Added
- **Reports & Analytics** ✅
  - Complete reports screen with real data
  - ReportsProvider for state management
  - Date range picker with custom range
  - Quick filters (Hari Ini, Minggu Ini, Bulan Ini)
  - Sales line chart with fl_chart
  - Summary cards (Total Omset, Total Transaksi, Rata-rata)
  - Top 5 products table with quantity and revenue
  - Payment method breakdown with icons
  - Pull-to-refresh functionality
  - Empty state handling
  - Chart tooltips with date and amount

### Changed
- Updated laporan_screen.dart with full implementation
- Added ReportsProvider with calculation logic
- Integrated with TransactionsProvider for data

### Technical
- Created ReportsProvider with StateNotifier
- Data models: ReportsData, TopProduct, PaymentMethodData, DailySales
- Chart implementation with fl_chart (LineChart)
- Date filtering and aggregation
- Product sales aggregation by productId
- Payment method aggregation
- Daily sales aggregation
- Compact currency formatting for chart labels

## [1.0.0-beta.4] - 2026-05-02

### Added
- **Transaction History** ✅
  - Complete transaction list screen with real data
  - TransactionsProvider for state management
  - Date range picker for filtering
  - Payment method filter (Cash, QRIS, Transfer)
  - Sync status indicator (pending count badge)
  - Transaction detail modal with full information
  - Retry sync for failed transactions
  - Pull-to-refresh functionality
  - Empty state handling
  - Offline cache support

### Changed
- Updated DatabaseHelper with transactions_cache table
- Added cacheTransaction, getCachedTransactions, markTransactionAsSynced methods
- Updated riwayat_screen.dart with full implementation
- Added date range display with clear button

### Technical
- Created TransactionsProvider with StateNotifier
- Integrated with ApiService for getTransactions
- Integrated with DatabaseHelper for caching
- Integrated with ConnectivityProvider for online/offline detection
- Date range filtering with DateTimeRange
- Payment method filtering
- Transaction detail modal with DraggableScrollableSheet

## [1.0.0-beta.3] - 2026-05-02

### Added
- **Product Form (Add/Edit)** ✅
  - Complete product form screen with validation
  - Add new product functionality
  - Edit existing product functionality
  - Form fields: nama, kategori, harga, stok, barcode, deskripsi
  - Category dropdown with 8 categories
  - Input validation (required fields, min/max values)
  - Number formatting for harga and stok
  - Image upload placeholder (camera icon)
  - Barcode scanner placeholder
  - Success/error feedback with SnackBar
  - Loading state during save
  - Cancel button for edit mode

### Changed
- Updated produk_screen.dart with Add and Edit navigation
- Added product form routes to app_router.dart
- Improved product list UI with edit/delete menu

### Technical
- Integrated ProductFormScreen with ProductsProvider
- Form validation with GlobalKey<FormState>
- TextEditingController for all input fields
- InputFormatters for number fields (digits only)
- GoRouter navigation with extra parameter for edit mode

## [1.0.0-beta.2] - 2026-05-02

### Added
- **Checkout Flow** ✅
  - Complete checkout screen with payment method selection
  - Support for Cash, QRIS, and Transfer Bank
  - Order summary display
  - Optional notes field
  - Online/offline transaction handling
  - Automatic cart clearing after checkout
  - Success dialog with sync status
  - Pending transaction queue for offline mode
  - Navigation integration from Kasir screen

### Changed
- Updated kasir_screen.dart to navigate to checkout screen
- Added checkout route to app_router.dart
- Improved cart modal with checkout button

### Technical
- Integrated CheckoutScreen with CartProvider
- Integrated with AuthProvider for user tracking
- Integrated with ConnectivityProvider for online/offline detection
- Integrated with DatabaseHelper for pending transactions
- UUID generation for transaction IDs

## [1.0.0-beta] - 2026-05-02

### Added - Phase 1 Complete (85%)

#### Core Features
- **Authentication System**
  - Login with email/password via Supabase Auth
  - Auto-login on app start
  - Secure token storage
  - Session management

- **Dashboard**
  - Real-time business metrics (omset, transaksi, rata-rata)
  - Top products display
  - Pull-to-refresh functionality
  - Offline cache support
  - Last updated timestamp

- **Kasir (POS) System**
  - Product grid with search
  - Category filtering
  - Shopping cart management
  - Add/remove items
  - Quantity controls
  - Stock validation
  - Cart persistence (Hive)
  - Real-time cart badge counter

- **Product Management**
  - Product list with search
  - Category badges
  - Stock warnings (low stock in red)
  - Delete product with confirmation
  - Pull-to-refresh
  - Empty state handling

- **Offline-First Architecture**
  - Hive for key-value storage
  - SQLite for relational data
  - Automatic sync when online
  - Pending transaction queue
  - CRUD operations queue
  - Smart caching system

- **State Management**
  - Riverpod for reactive state
  - Cart provider
  - Products provider
  - Dashboard provider
  - Auth provider
  - Connectivity provider

- **UI/UX**
  - Material Design 3
  - Custom theme (purple primary)
  - Bottom navigation
  - Responsive layouts
  - Loading states
  - Error handling
  - Empty states
  - Pull-to-refresh

#### Technical Infrastructure
- **Local Storage**
  - Hive boxes (auth, settings, cart, cache)
  - SQLite tables (pending_transactions, products_cache, sync_queue)
  - Automatic cache management

- **API Integration**
  - Dio HTTP client
  - Retry logic with exponential backoff
  - Error interceptors
  - Logging interceptors
  - CORS handling

- **Sync Service**
  - FIFO queue processing
  - Retry failed operations
  - Conflict resolution
  - Sync status tracking

- **Platform Support**
  - ✅ Web (Chrome)
  - ✅ macOS Desktop
  - ✅ Android (ready)
  - ✅ iOS (ready)

### Changed
- Updated CORS configuration to allow all localhost origins
- Improved error messages for better UX
- Optimized cache strategy for better performance

### Fixed
- Hive initialization on web platform
- Connectivity provider type compatibility
- CardTheme type error in theme configuration
- Auth provider Hive box access on web
- CORS errors for local development

### Technical Details

#### Dependencies
- flutter: SDK
- flutter_riverpod: ^2.6.1
- dio: ^5.4.0
- hive: ^2.2.3
- hive_flutter: ^1.1.0
- sqflite: ^2.3.2
- supabase_flutter: ^2.3.4
- go_router: ^13.2.0
- connectivity_plus: ^5.0.2
- intl: ^0.19.0
- And more...

#### Code Statistics
- **Total Files**: 50+
- **Lines of Code**: ~8,000+
- **Screens**: 9 (Splash, Login, Dashboard, Kasir, Produk, Riwayat, Laporan, AI Assistant, Pengaturan)
- **Providers**: 6 (Auth, Cart, Products, Dashboard, Connectivity, Sync)
- **Models**: 4 (Product, Transaction, CartItem, DashboardData)

#### Performance
- **App Size**: ~15 MB (debug)
- **Startup Time**: <2s
- **Hot Reload**: <1s
- **Build Time**: ~20s (web)

### Known Issues
- [ ] Web platform doesn't support Hive fully (using fallback)
- [ ] SQLite not available on web (using in-memory storage)
- [ ] Some deprecated warnings (withOpacity)

### Migration Notes
- No breaking changes
- First release

## [0.1.0] - 2026-04-25

### Added
- Initial project setup
- Spec documents (requirements, design, tasks)
- Project structure
- Core constants and utilities

---

## Version History

- **1.0.0-beta** (2026-05-02) - Phase 1 Complete
- **0.1.0** (2026-04-25) - Initial Setup

## Upcoming Releases

### v1.1.0 - Phase 2 (Planned: Week 2)
- Transaction history
- Reports & analytics
- AI Assistant
- Checkout flow

### v1.2.0 - Phase 3 (Planned: Week 3)
- Barcode scanner
- Receipt printer
- Advanced features

### v2.0.0 - Phase 4 (Planned: Week 4-5)
- Multi-store support
- Employee management
- Advanced analytics

---

**Maintained by**: Solo Developer
**Last Updated**: 2026-05-02
