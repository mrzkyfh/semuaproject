# OmzetAI Mobile - Smart POS System

Aplikasi mobile Point of Sale (POS) dengan AI Assistant yang dibangun menggunakan Flutter.

## 🚀 Features

### ✅ Implemented (Phase 1)
- **Authentication** - Login dengan Supabase Auth
- **Dashboard** - Metrics bisnis real-time (omset, transaksi, produk terlaris)
- **Kasir (POS)** - Sistem kasir dengan cart management
- **Manajemen Produk** - CRUD produk dengan search & filter
- **Offline-First** - App tetap berjalan tanpa internet
- **Auto Sync** - Sinkronisasi otomatis saat online
- **Cart Persistence** - Keranjang tersimpan di local storage
- **Smart Caching** - Cache data untuk performa optimal

### 🔄 In Progress (Phase 2)
- Riwayat Transaksi
- Laporan & Analytics
- AI Assistant Chat
- Checkout Flow
- Barcode Scanner

## 🏗️ Architecture

### Tech Stack
- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **Local Storage**: Hive (key-value) + SQLite (relational)
- **Backend**: Cloudflare Workers (Hono.js)
- **Database**: Supabase (PostgreSQL)
- **AI**: Cerebras API (Llama 3.1)

### Architecture Pattern
```
┌─────────────────────────────────────────┐
│           Presentation Layer            │
│  (Screens, Widgets, Providers)          │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│            Domain Layer                 │
│  (Business Logic, Use Cases)            │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│             Data Layer                  │
│  (API Service, Local Storage, Models)   │
└─────────────────────────────────────────┘
```

### Offline-First Flow
```
User Action
    ↓
Check Connectivity
    ├─ Online  → API Call → Cache → Update UI
    └─ Offline → Local Storage → Sync Queue → Update UI
                      ↓
                 When Online
                      ↓
                Process Sync Queue (FIFO)
```

## 📦 Project Structure

```
lib/
├── core/
│   ├── constants/      # API, storage, app constants
│   ├── theme/          # App theme & colors
│   └── utils/          # Formatters & helpers
├── data/
│   ├── datasources/
│   │   ├── local/      # Hive & SQLite
│   │   └── remote/     # API service
│   ├── models/         # Data models
│   └── services/       # Sync service
├── presentation/
│   ├── providers/      # Riverpod providers
│   ├── screens/        # UI screens
│   └── widgets/        # Reusable widgets
├── routes/             # App routing
├── app.dart            # App widget
└── main.dart           # Entry point
```

## 🛠️ Setup & Installation

### Prerequisites
- Flutter SDK 3.x or higher
- Dart SDK 3.x or higher
- Android Studio / Xcode (for mobile)
- Chrome (for web testing)

### Installation Steps

1. **Clone the repository**
```bash
cd OmzetAi-Mobile/flutter_app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code (Hive adapters)**
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. **Configure API endpoints**
Edit `lib/core/constants/api_constants.dart`:
```dart
static const String baseUrl = 'https://your-backend-url.workers.dev';
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key';
```

5. **Run the app**

**Web:**
```bash
flutter run -d chrome
```

**Android:**
```bash
flutter run -d android
```

**iOS:**
```bash
flutter run -d ios
```

**macOS:**
```bash
flutter run -d macos
```

## 🧪 Testing

### Run Tests
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widget_test.dart
```

### Code Analysis
```bash
flutter analyze
```

## 📱 Build for Production

### Android (APK)
```bash
flutter build apk --release
```

### Android (App Bundle)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🔧 Configuration

### Environment Variables
Create `.env` file (not tracked in git):
```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
API_BASE_URL=https://your-backend.workers.dev
```

### Backend Configuration
Backend repository: `../backend/`

Deploy backend:
```bash
cd ../backend
npx wrangler deploy
```

## 📊 Database Schema

### Local Storage (Hive)
- `auth_box` - Authentication tokens
- `settings_box` - App settings
- `cart_box` - Shopping cart items
- `cache_box` - API response cache

### Local Storage (SQLite)
- `pending_transactions` - Offline transaction queue
- `products_cache` - Product cache
- `sync_queue` - CRUD operations queue

### Remote Database (Supabase)
- `products` - Product catalog
- `transactions` - Transaction history
- `users` - User accounts

## 🎯 Development Roadmap

### Phase 1: Foundation ✅ (Week 1)
- [x] Project setup
- [x] Authentication
- [x] Dashboard
- [x] Kasir (POS)
- [x] Product management
- [x] Offline support
- [x] State management

### Phase 2: Core Features 🔄 (Week 2)
- [ ] Transaction history
- [ ] Reports & analytics
- [ ] AI Assistant
- [ ] Checkout flow
- [ ] Payment methods

### Phase 3: Advanced Features (Week 3)
- [ ] Barcode scanner
- [ ] Receipt printer
- [ ] Multi-store support
- [ ] Employee management

### Phase 4: Polish & Testing (Week 4)
- [ ] UI/UX refinement
- [ ] Performance optimization
- [ ] Unit tests
- [ ] Integration tests

### Phase 5: Deployment (Week 5)
- [ ] Android release
- [ ] iOS release
- [ ] Web deployment

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📝 License

This project is private and proprietary.

## 👥 Team

- **Developer**: Solo Developer
- **Timeline**: 6 weeks
- **Status**: Phase 1 Complete (85%)

## 📞 Support

For issues and questions:
- Create an issue in the repository
- Contact: [your-email@example.com]

## 🎉 Acknowledgments

- Flutter Team for the amazing framework
- Supabase for backend infrastructure
- Cloudflare for Workers platform
- Cerebras for AI capabilities

---

**Last Updated**: 2026-05-02
**Version**: 1.0.0-beta
**Status**: Active Development
