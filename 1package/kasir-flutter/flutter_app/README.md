# OmzetAi Flutter Mobile App

Flutter mobile application untuk POS system dengan backend-driven architecture.

## Getting Started

### Prerequisites
- Flutter SDK 3.16.0 or higher
- Dart SDK 3.2.0 or higher
- Android Studio / Xcode
- VS Code with Flutter extension

### Installation

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run tests
flutter test

# Build release
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

## Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── errors/
├── data/
│   ├── models/
│   ├── repositories/
│   ├── datasources/
│   └── sync/
├── domain/
│   ├── entities/
│   └── usecases/
├── presentation/
│   ├── providers/
│   ├── screens/
│   └── widgets/
└── routes/
```

## Features

- ✅ Dashboard with business metrics
- ✅ POS (Kasir) with offline support
- ✅ Product management
- ✅ Transaction history
- ✅ Reports & analytics
- ✅ AI Assistant
- ✅ Offline-first architecture
- ✅ Auto-sync when online

## Backend

Backend API: https://omzetai-backend.mrzkyfh.workers.dev

## Database

Supabase PostgreSQL with Row Level Security (RLS)

## State Management

Riverpod for reactive state management

## Local Storage

- Hive for key-value storage
- SQLite for relational data

## Testing

```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Integration tests
flutter test test/integration/
```

## Deployment

### Android
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ipa --release
```

## License

Proprietary - OmzetAi Team

## Support

For support, email: support@omzetai.com
