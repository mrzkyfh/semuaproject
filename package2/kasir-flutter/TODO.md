# TODO List - OmzetAI Mobile

## 🔥 High Priority (Phase 1 Completion)

### Bugs & Fixes
- [ ] Fix deprecated `withOpacity` warnings (use `withValues()`)
- [ ] Fix `activeColor` deprecated warning in Switch widget
- [ ] Add proper error handling for Supabase initialization failures
- [ ] Handle network timeout errors gracefully

### Missing Features
- [x] Implement checkout flow
  - [x] Payment method selection (Cash, QRIS, Transfer)
  - [x] Transaction confirmation
  - [x] Receipt generation
  - [x] Clear cart after checkout
- [x] Add product form (Add/Edit)
  - [x] Form validation
  - [x] Category dropdown
  - [x] Image upload (placeholder)
- [ ] Implement sync indicator in UI
  - [ ] Show pending sync count
  - [ ] Manual sync button
  - [ ] Sync status badge

### Testing
- [ ] Test offline mode thoroughly
- [ ] Test sync service with real data
- [ ] Test cart persistence across app restarts
- [ ] Test on real Android device
- [ ] Test on real iOS device

## 📋 Phase 2: Core Features (Week 2)

### Transaction History
- [x] Create transaction list screen
- [x] Implement date filter
- [x] Implement payment method filter
- [x] Show sync status (synced/pending)
- [x] Transaction detail screen
- [x] Retry failed transactions

### Reports & Analytics
- [x] Implement date range picker
- [x] Quick filters (today, week, month)
- [x] Sales chart
- [x] Top products table
- [x] Payment method breakdown
- [ ] Export to PDF (optional)
- [ ] Export to CSV (optional)

### AI Assistant
- [x] Integrate AI chat API
- [x] Implement markdown formatter
- [x] Chat history persistence
- [x] Quick prompts
- [x] AI insights panel
- [x] Fallback system for AI errors

## 🚀 Phase 3: Advanced Features (Week 3)

### Barcode Scanner
- [x] Add camera permission
- [x] Implement barcode scanner
- [x] Auto-add product on scan
- [x] Handle barcode not found
- [x] Integrate with Kasir screen
- [x] Integrate with Product Form screen

### Product Management
- [ ] Bulk import products (CSV)
- [ ] Product categories management
- [ ] Low stock alerts
- [ ] Product images
- [ ] Product variants (size, color)

### Offline Sync
- [ ] Background sync service
- [ ] Sync conflict resolution
- [ ] Sync progress indicator
- [ ] Sync history log

## 🎨 UI/UX Improvements

### Design
- [ ] Add app logo
- [ ] Add product placeholder images
- [ ] Improve loading states with skeleton loaders
- [ ] Add haptic feedback
- [ ] Improve animations
- [ ] Dark mode support

### Accessibility
- [ ] Add semantic labels
- [ ] Improve contrast ratios
- [ ] Support screen readers
- [ ] Keyboard navigation

### Responsive
- [ ] Tablet layout optimization
- [ ] Landscape orientation support
- [ ] Desktop layout (web/macOS)

## 🧪 Testing & Quality

### Unit Tests
- [ ] Model tests (Product, Transaction, CartItem)
- [ ] Provider tests (Cart, Products, Dashboard)
- [ ] Service tests (API, Sync, Hive)
- [ ] Utility tests (Formatters)

### Widget Tests
- [ ] Screen tests (all 9 screens)
- [ ] Widget tests (ProductCard, CartItem, etc)
- [ ] Navigation tests

### Integration Tests
- [ ] Login flow
- [ ] Checkout flow
- [ ] Product CRUD flow
- [ ] Offline sync flow

### Performance
- [ ] Profile app performance
- [ ] Optimize image loading
- [ ] Reduce memory usage
- [ ] Optimize database queries

## 📱 Platform Specific

### Android
- [ ] Configure app signing
- [ ] Generate release keystore
- [ ] Test on multiple devices
- [ ] Optimize APK size
- [ ] Add app icon
- [ ] Add splash screen

### iOS
- [ ] Configure code signing
- [ ] Test on multiple devices
- [ ] Optimize IPA size
- [ ] Add app icon
- [ ] Add splash screen

### Web
- [ ] Implement proper web storage (IndexedDB)
- [ ] PWA support
- [ ] Service worker for offline
- [ ] Optimize bundle size

## 🔐 Security

- [ ] Implement token refresh logic
- [ ] Add biometric authentication (optional)
- [ ] Encrypt sensitive data in local storage
- [ ] Implement rate limiting
- [ ] Add CSRF protection
- [ ] Security audit

## 📚 Documentation

- [x] README.md
- [x] DEVELOPMENT.md
- [x] CHANGELOG.md
- [x] TODO.md
- [ ] API documentation
- [ ] User guide
- [ ] Troubleshooting guide
- [ ] Deployment guide

## 🚢 Deployment

### Preparation
- [ ] Environment configuration
- [ ] Build scripts
- [ ] CI/CD pipeline
- [ ] Monitoring setup (Firebase Analytics, Crashlytics)

### App Stores
- [ ] Google Play Store listing
  - [ ] Screenshots
  - [ ] Description
  - [ ] Feature graphic
  - [ ] Privacy policy
- [ ] Apple App Store listing
  - [ ] Screenshots
  - [ ] Description
  - [ ] App preview video
  - [ ] Privacy policy

## 🎯 Future Enhancements (Phase 4+)

### Advanced Features
- [ ] Multi-store support
- [ ] Employee management
- [ ] Customer loyalty program
- [ ] Inventory forecasting
- [ ] WhatsApp integration
- [ ] Receipt printer support
- [ ] Real-time sync (WebSocket)
- [ ] Multi-language support (i18n)

### Analytics
- [ ] Advanced business analytics
- [ ] Customer insights
- [ ] Product performance analysis
- [ ] Sales forecasting

### Integration
- [ ] Payment gateway integration
- [ ] Accounting software integration
- [ ] E-commerce platform integration

## 📊 Metrics & Goals

### Performance Goals
- [ ] App startup < 2s
- [ ] Hot reload < 1s
- [ ] API response < 500ms
- [ ] Offline mode works 100%

### Quality Goals
- [ ] Code coverage > 80%
- [ ] Zero critical bugs
- [ ] < 5 known issues
- [ ] User rating > 4.5

### Business Goals
- [ ] 100+ active users
- [ ] 1000+ transactions/month
- [ ] < 1% crash rate
- [ ] > 90% user retention

---

## Legend
- [ ] Not started
- [x] Completed
- 🔥 High priority
- 🐛 Bug
- ✨ Enhancement
- 📝 Documentation
- 🧪 Testing

---

**Last Updated**: 2026-05-02
**Phase**: 3 (Barcode Scanner Complete ✅)
**Next Milestone**: Phase 3 - Product Management & Offline Sync
