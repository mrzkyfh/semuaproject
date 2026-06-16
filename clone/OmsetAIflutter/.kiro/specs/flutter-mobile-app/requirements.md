# Flutter Mobile App - Requirements Document

## 1. BUSINESS REQUIREMENTS

### 1.1 Project Goal
Migrate OmzetAi POS system dari Next.js web app ke Flutter mobile app dengan **semua fitur yang sama**, tanpa ada yang kurang sedikitpun.

### 1.2 Target Users
- **Primary**: Pemilik toko/warung (solo entrepreneur)
- **Secondary**: Kasir/staff toko
- **Platform**: Android & iOS

### 1.3 Success Criteria
- ✅ Semua fitur web tersedia di mobile
- ✅ App bisa digunakan offline
- ✅ Sync otomatis saat online
- ✅ Response time < 2 detik
- ✅ Crash rate < 1%
- ✅ User rating > 4.5 stars

---

## 2. FUNCTIONAL REQUIREMENTS

### 2.1 Authentication & Authorization

#### FR-AUTH-001: User Login
**Priority**: P0 (Critical)  
**Description**: User dapat login menggunakan email dan password  
**Acceptance Criteria**:
- User dapat input email dan password
- Validasi format email
- Password minimal 6 karakter
- Show/hide password toggle
- Error message jika login gagal
- Remember me option
- Auto-login jika token masih valid

#### FR-AUTH-002: User Logout
**Priority**: P0 (Critical)  
**Description**: User dapat logout dari aplikasi  
**Acceptance Criteria**:
- Logout button di settings screen
- Konfirmasi sebelum logout
- Clear auth token dari storage
- Clear cache data
- Redirect ke login screen

#### FR-AUTH-003: Token Management
**Priority**: P0 (Critical)  
**Description**: Automatic token refresh dan handling  
**Acceptance Criteria**:
- Auto refresh token sebelum expired
- Handle 401 error (token expired)
- Logout otomatis jika refresh gagal
- Secure token storage (encrypted)

---

### 2.2 Dashboard

#### FR-DASH-001: Business Metrics Display
**Priority**: P0 (Critical)  
**Description**: Tampilkan metrik bisnis hari ini  
**Acceptance Criteria**:
- Omset hari ini (formatted Rupiah)
- Jumlah transaksi hari ini
- Rata-rata nilai transaksi
- Jumlah produk stok rendah
- Update otomatis setiap 30 detik
- Pull-to-refresh untuk manual update

#### FR-DASH-002: Sales Chart
**Priority**: P1 (High)  
**Description**: Grafik penjualan 7 hari terakhir  
**Acceptance Criteria**:
- Bar chart dengan 7 data points
- Label hari (Sen, Sel, Rab, dll)
- Tooltip saat tap bar
- Smooth animation
- Responsive layout

#### FR-DASH-003: Top Products Table
**Priority**: P1 (High)  
**Description**: Tabel 10 produk terlaris  
**Acceptance Criteria**:
- Nama produk
- Quantity terjual
- Total omset
- Sortable by qty atau omset
- Scrollable table

#### FR-DASH-004: Low Stock Alert
**Priority**: P1 (High)  
**Description**: Alert untuk produk stok rendah  
**Acceptance Criteria**:
- Badge count di metric card
- List produk stok rendah
- Link ke product management
- Visual indicator (red badge)

#### FR-DASH-005: Offline Mode
**Priority**: P0 (Critical)  
**Description**: Dashboard tetap berfungsi offline  
**Acceptance Criteria**:
- Show cached data saat offline
- Timestamp "Last updated: X minutes ago"
- Offline indicator di top bar
- Auto-refresh saat online kembali

---

### 2.3 Kasir (POS)

#### FR-POS-001: Product Grid Display
**Priority**: P0 (Critical)  
**Description**: Tampilkan semua produk dalam grid  
**Acceptance Criteria**:
- Grid layout 2 kolom (portrait) / 3 kolom (landscape)
- Product card dengan: nama, kategori, harga, stok
- Product image atau placeholder
- Add to cart button
- Disable button jika stok habis
- Lazy loading untuk performance

#### FR-POS-002: Product Search
**Priority**: P0 (Critical)  
**Description**: Search produk by nama atau kategori  
**Acceptance Criteria**:
- Search bar di top
- Real-time search (debounced)
- Search by nama produk
- Search by kategori
- Clear search button
- Keyboard shortcut (F3 atau Cmd+F)

#### FR-POS-003: Category Filter
**Priority**: P1 (High)  
**Description**: Filter produk by kategori  
**Acceptance Criteria**:
- Horizontal scrollable category chips
- "All Products" default
- Active state indicator
- Category count badge
- Persist selected category

#### FR-POS-004: Shopping Cart
**Priority**: P0 (Critical)  
**Description**: Keranjang belanja untuk transaksi  
**Acceptance Criteria**:
- Cart panel (bottom sheet atau side panel)
- List items dengan: nama, qty, harga, subtotal
- Increment/decrement qty
- Remove item button
- Total amount calculation
- Empty cart state
- Cart badge count

#### FR-POS-005: Checkout Process
**Priority**: P0 (Critical)  
**Description**: Proses checkout transaksi  
**Acceptance Criteria**:
- Payment method selection (Tunai, QRIS, Transfer)
- Total amount display
- Checkout button
- Loading state saat processing
- Success confirmation
- Print receipt option
- Clear cart after success

#### FR-POS-006: Offline Checkout
**Priority**: P0 (Critical)  
**Description**: Checkout tetap bisa dilakukan offline  
**Acceptance Criteria**:
- Save transaction to pending queue
- Show "Pending sync" status
- Update local stock cache
- Optimistic UI update
- Auto-sync saat online
- Retry failed transactions

#### FR-POS-007: Barcode Scanner
**Priority**: P2 (Medium)  
**Description**: Scan barcode untuk add product  
**Acceptance Criteria**:
- Camera permission request
- Barcode scanner UI
- Auto-add product saat scan
- Support multiple barcode formats
- Fallback to manual search

---

### 2.4 Product Management

#### FR-PROD-001: Product List
**Priority**: P0 (Critical)  
**Description**: List semua produk dengan search  
**Acceptance Criteria**:
- List view dengan product details
- Search by nama atau barcode
- Sort by: nama, harga, stok
- Filter by kategori
- Pull-to-refresh
- Pagination (load more)

#### FR-PROD-002: Add Product
**Priority**: P0 (Critical)  
**Description**: Tambah produk baru  
**Acceptance Criteria**:
- Form fields: nama, harga, stok, stok_minimum, kategori, barcode
- Validation untuk required fields
- Number input untuk harga dan stok
- Category dropdown
- Barcode scanner option
- Save button
- Success/error feedback

#### FR-PROD-003: Edit Product
**Priority**: P0 (Critical)  
**Description**: Edit produk existing  
**Acceptance Criteria**:
- Pre-filled form dengan data existing
- Same validation as add
- Update button
- Confirm before save
- Success/error feedback

#### FR-PROD-004: Delete Product
**Priority**: P1 (High)  
**Description**: Hapus produk  
**Acceptance Criteria**:
- Delete button dengan confirmation
- Warning jika produk pernah dijual
- Soft delete (mark as inactive)
- Success/error feedback

#### FR-PROD-005: Stock Management
**Priority**: P1 (High)  
**Description**: Update stok produk  
**Acceptance Criteria**:
- Quick stock adjustment
- Add/subtract stock
- Stock history log
- Low stock indicator
- Auto-update after transaction

#### FR-PROD-006: Offline Product Management
**Priority**: P1 (High)  
**Description**: CRUD produk tetap bisa offline  
**Acceptance Criteria**:
- Save changes to pending queue
- Show "Pending sync" badge
- Optimistic UI update
- Auto-sync saat online
- Conflict resolution

---

### 2.5 Transaction History

#### FR-TRANS-001: Transaction List
**Priority**: P0 (Critical)  
**Description**: List semua transaksi  
**Acceptance Criteria**:
- List view dengan: tanggal, total, metode bayar, status
- Sort by date (newest first)
- Filter by date range
- Filter by payment method
- Filter by status (paid, pending, synced)
- Pull-to-refresh
- Pagination

#### FR-TRANS-002: Transaction Details
**Priority**: P1 (High)  
**Description**: Detail transaksi  
**Acceptance Criteria**:
- Transaction ID
- Date & time
- Items list dengan qty dan harga
- Subtotal per item
- Total amount
- Payment method
- Status (paid, pending sync, synced, failed)
- Retry button untuk failed transactions

#### FR-TRANS-003: Sync Status Indicator
**Priority**: P0 (Critical)  
**Description**: Indicator status sync transaksi  
**Acceptance Criteria**:
- Badge: "Synced", "Pending", "Syncing", "Failed"
- Color coding (green, yellow, blue, red)
- Sync progress indicator
- Last sync timestamp
- Manual retry button

---

### 2.6 Reports

#### FR-REPORT-001: Date Range Selection
**Priority**: P0 (Critical)  
**Description**: Pilih range tanggal untuk laporan  
**Acceptance Criteria**:
- Quick filters: Today, Week, Month
- Custom date range picker
- Date validation
- Apply button
- Clear filter button

#### FR-REPORT-002: Summary Metrics
**Priority**: P0 (Critical)  
**Description**: Metrik summary untuk range terpilih  
**Acceptance Criteria**:
- Total omset
- Total transaksi
- Rata-rata transaksi
- Metode bayar terbanyak
- Comparison dengan period sebelumnya

#### FR-REPORT-003: Sales Chart
**Priority**: P1 (High)  
**Description**: Chart penjualan untuk range terpilih  
**Acceptance Criteria**:
- Line chart atau bar chart
- X-axis: tanggal
- Y-axis: omset
- Tooltip on tap
- Zoom & pan support

#### FR-REPORT-004: Top Products Report
**Priority**: P1 (High)  
**Description**: Produk terlaris untuk range terpilih  
**Acceptance Criteria**:
- Table dengan: nama, qty, omset
- Sort by qty atau omset
- Export to CSV/PDF
- Share report

#### FR-REPORT-005: Export Report
**Priority**: P2 (Medium)  
**Description**: Export laporan ke file  
**Acceptance Criteria**:
- Export format: PDF, CSV, Excel
- Include chart image
- Email report option
- Share via WhatsApp/Telegram

---

### 2.7 AI Assistant

#### FR-AI-001: Chat Interface
**Priority**: P1 (High)  
**Description**: Chat dengan AI assistant  
**Acceptance Criteria**:
- Chat bubble UI (user vs AI)
- Text input field
- Send button
- Loading indicator saat AI processing
- Scroll to bottom on new message
- Message history (last 20 messages)

#### FR-AI-002: Quick Prompts
**Priority**: P1 (High)  
**Description**: Quick action buttons untuk pertanyaan umum  
**Acceptance Criteria**:
- 4-6 quick prompt buttons
- Examples: "Performa penjualan?", "Produk untuk promo?", "Cara tingkatkan omset?"
- Tap to send prompt
- Customizable prompts

#### FR-AI-003: AI Insights Panel
**Priority**: P1 (High)  
**Description**: Panel rekomendasi AI  
**Acceptance Criteria**:
- Business metrics summary
- Top products
- Low stock alerts
- AI recommendations (markdown formatted)
- Refresh button
- Last updated timestamp

#### FR-AI-004: Markdown Formatting
**Priority**: P1 (High)  
**Description**: Format AI response dengan markdown  
**Acceptance Criteria**:
- Bold text (**text**)
- Bullet points (•)
- Numbered lists (1., 2., 3.)
- Code blocks (`code`)
- Emoji support
- Proper line spacing

#### FR-AI-005: Fallback Mode
**Priority**: P0 (Critical)  
**Description**: Fallback saat AI error  
**Acceptance Criteria**:
- Detect AI API error
- Switch to template responses
- Show "Using template mode" indicator
- Template responses untuk common questions
- Retry AI button

#### FR-AI-006: Offline AI
**Priority**: P2 (Medium)  
**Description**: AI assistant saat offline  
**Acceptance Criteria**:
- Show "Offline mode" message
- Disable chat input
- Show cached insights
- Enable saat online kembali

---

### 2.8 Settings

#### FR-SET-001: Profile Management
**Priority**: P1 (High)  
**Description**: Manage user profile  
**Acceptance Criteria**:
- Display user info (email, name)
- Edit profile button
- Change password
- Profile picture upload

#### FR-SET-002: App Settings
**Priority**: P1 (High)  
**Description**: Configure app settings  
**Acceptance Criteria**:
- Theme toggle (Light/Dark)
- Language selection (ID/EN)
- Notification settings
- Auto-sync toggle
- Cache management

#### FR-SET-003: Sync Settings
**Priority**: P0 (Critical)  
**Description**: Configure sync behavior  
**Acceptance Criteria**:
- Auto-sync toggle
- Sync frequency (immediate, hourly, daily)
- Sync on WiFi only option
- Manual sync button
- Clear pending queue button

#### FR-SET-004: About & Help
**Priority**: P2 (Medium)  
**Description**: App info dan help  
**Acceptance Criteria**:
- App version
- Terms & conditions
- Privacy policy
- Help & FAQ
- Contact support

---

## 3. NON-FUNCTIONAL REQUIREMENTS

### 3.1 Performance

#### NFR-PERF-001: Response Time
**Priority**: P0 (Critical)  
**Description**: App harus responsive  
**Acceptance Criteria**:
- Screen load time < 2 detik
- API call response < 3 detik
- Smooth scrolling (60 FPS)
- No janky animations

#### NFR-PERF-002: Memory Usage
**Priority**: P1 (High)  
**Description**: Efficient memory management  
**Acceptance Criteria**:
- Memory usage < 200 MB
- No memory leaks
- Proper disposal of controllers
- Image caching optimization

#### NFR-PERF-003: Battery Usage
**Priority**: P1 (High)  
**Description**: Minimal battery drain  
**Acceptance Criteria**:
- Background sync optimized
- No unnecessary wake locks
- Efficient network calls
- Battery usage < 5% per hour

### 3.2 Security

#### NFR-SEC-001: Data Encryption
**Priority**: P0 (Critical)  
**Description**: Sensitive data harus encrypted  
**Acceptance Criteria**:
- Auth token encrypted in storage
- HTTPS for all API calls
- No sensitive data in logs
- Secure local database

#### NFR-SEC-002: Authentication
**Priority**: P0 (Critical)  
**Description**: Secure authentication  
**Acceptance Criteria**:
- JWT token based auth
- Token expiry handling
- Secure token storage
- Auto-logout on token expired

#### NFR-SEC-003: API Security
**Priority**: P0 (Critical)  
**Description**: Secure API communication  
**Acceptance Criteria**:
- No API keys in app code
- Auth token in headers
- Request validation
- Rate limiting

### 3.3 Reliability

#### NFR-REL-001: Offline Support
**Priority**: P0 (Critical)  
**Description**: App tetap berfungsi offline  
**Acceptance Criteria**:
- Core features work offline
- Data cached locally
- Sync when online
- No data loss

#### NFR-REL-002: Error Handling
**Priority**: P0 (Critical)  
**Description**: Graceful error handling  
**Acceptance Criteria**:
- User-friendly error messages
- Retry mechanism
- Fallback strategies
- Error logging

#### NFR-REL-003: Crash Rate
**Priority**: P0 (Critical)  
**Description**: Minimal app crashes  
**Acceptance Criteria**:
- Crash rate < 1%
- Crash reporting enabled
- Auto-recovery from crashes
- Error boundaries

### 3.4 Usability

#### NFR-USE-001: User Interface
**Priority**: P0 (Critical)  
**Description**: Intuitive dan user-friendly UI  
**Acceptance Criteria**:
- Material Design guidelines
- Consistent UI patterns
- Clear navigation
- Accessible (WCAG AA)

#### NFR-USE-002: Onboarding
**Priority**: P1 (High)  
**Description**: Easy onboarding untuk new users  
**Acceptance Criteria**:
- Welcome screen
- Feature tour (optional)
- Quick start guide
- Help tooltips

#### NFR-USE-003: Feedback
**Priority**: P1 (High)  
**Description**: Clear user feedback  
**Acceptance Criteria**:
- Loading indicators
- Success/error messages
- Progress indicators
- Haptic feedback

### 3.5 Compatibility

#### NFR-COMP-001: Platform Support
**Priority**: P0 (Critical)  
**Description**: Support Android dan iOS  
**Acceptance Criteria**:
- Android 5.0+ (API 21+)
- iOS 12.0+
- Tablet support
- Landscape orientation

#### NFR-COMP-002: Device Support
**Priority**: P1 (High)  
**Description**: Support berbagai device sizes  
**Acceptance Criteria**:
- Phone (small, medium, large)
- Tablet (7", 10")
- Responsive layout
- Adaptive UI

---

## 4. CONSTRAINTS

### 4.1 Technical Constraints
- Must use existing Cloudflare Workers backend
- Must use existing Supabase database
- Must support offline mode
- Must sync data when online
- Must not store API keys in app

### 4.2 Business Constraints
- Solo developer (no team)
- Timeline: As fast as possible
- Budget: Minimal (use free tiers)
- Must have all web features

### 4.3 Regulatory Constraints
- GDPR compliance (data privacy)
- App Store guidelines
- Play Store guidelines
- Indonesian regulations

---

## 5. ASSUMPTIONS

1. Backend API sudah stable dan tested
2. Supabase database schema tidak berubah
3. User memiliki smartphone dengan internet
4. User familiar dengan POS systems
5. Backend dapat handle mobile traffic

---

## 6. DEPENDENCIES

### 6.1 External Dependencies
- Cloudflare Workers (backend)
- Supabase (database + auth)
- Cerebras AI (AI features)
- Telegram Bot (notifications)

### 6.2 Internal Dependencies
- Design document approved
- API contract finalized
- Test data available
- Development environment ready

---

## 7. RISKS & MITIGATION

### 7.1 Technical Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Offline sync conflicts | High | Medium | Implement conflict resolution strategy |
| API changes breaking app | High | Low | Version API, backward compatibility |
| Performance issues | Medium | Medium | Optimize early, profile regularly |
| Security vulnerabilities | High | Low | Security audit, penetration testing |

### 7.2 Business Risks

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| Timeline delays | Medium | High | Prioritize P0 features, MVP approach |
| User adoption low | High | Medium | User testing, feedback loop |
| Competitor features | Medium | Medium | Continuous improvement |

---

## 8. SUCCESS METRICS

### 8.1 Technical Metrics
- App load time < 2 seconds
- API response time < 3 seconds
- Crash rate < 1%
- Offline success rate > 95%
- Sync success rate > 99%

### 8.2 Business Metrics
- User rating > 4.5 stars
- Daily active users > 100
- Transaction completion rate > 95%
- User retention > 80% (30 days)

### 8.3 User Satisfaction
- NPS score > 50
- Feature usage > 70%
- Support tickets < 5 per week
- Positive reviews > 80%

---

## 9. ACCEPTANCE CRITERIA

### 9.1 Feature Completeness
- ✅ All web features implemented
- ✅ Offline mode working
- ✅ Sync functionality stable
- ✅ AI assistant functional
- ✅ No critical bugs

### 9.2 Quality Standards
- ✅ Unit test coverage > 80%
- ✅ Integration tests passing
- ✅ Performance benchmarks met
- ✅ Security audit passed
- ✅ Accessibility compliant

### 9.3 Documentation
- ✅ User guide available
- ✅ API documentation updated
- ✅ Code documented
- ✅ Deployment guide ready

---

## 10. SIGN-OFF

### 10.1 Stakeholder Approval
- [ ] Product Owner
- [ ] Technical Lead
- [ ] QA Lead
- [ ] Business Owner

### 10.2 Review History
| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2026-05-02 | Dev Team | Initial requirements |

---

**Document Status**: Draft  
**Next Review**: After design approval  
**Approval Required**: Yes
