# POS App — Automated Testing System

A production-ready testing infrastructure for a Flutter + Node.js + Supabase POS application.

---

## Project Structure

```
.
├── app/                          # Flutter mobile app
│   └── test/
│       ├── unit/                 # Unit tests (services, models)
│       ├── widget/               # Widget tests (UI components)
│       └── integration/          # Full app flow tests
│
├── backend/                      # Node.js REST API
│   └── tests/
│       ├── unit/                 # Service-level unit tests
│       └── integration/          # DB + API integration tests
│
├── testing/                      # Central test suite
│   ├── api/                      # API endpoint tests (Mocha + Chai)
│   ├── security/                 # Auth & security tests
│   ├── performance/              # Load tests (k6)
│   ├── ui/                       # UI automation (Appium placeholder)
│   ├── data/                     # Shared test fixtures (JSON)
│   ├── utils/                    # Reusable helpers
│   ├── config/                   # Environment configuration
│   ├── reports/
│   │   ├── allure-results/       # Raw test results (auto-generated)
│   │   └── allure-report/        # HTML dashboard (auto-generated)
│   ├── package.json
│   ├── .mocharc.js
│   └── run-tests.sh              # Master test runner
│
└── .github/
    └── workflows/
        └── test.yml              # CI/CD pipeline
```

---

## Quick Start

### 1. Install Dependencies

```bash
# Install Node.js test dependencies
cd testing
npm install

# Install Allure CLI (requires Java 17+)
npm install -g allure-commandline

# Install k6 for performance tests (macOS)
brew install k6
```

### 2. Configure Environment

```bash
# Copy and edit environment config
# testing/config/env.js — set your API base URL for dev/prod
```

Set environment variables (or use a `.env` file):

```bash
export TEST_ENV=dev
export API_BASE_URL=http://localhost:3000
export TEST_AUTH_TOKEN=your-test-jwt-token
```

### 3. Run All Tests + Open Dashboard

```bash
cd testing
bash run-tests.sh
```

Or run individual suites:

```bash
# API tests only
npm run test:api

# Security tests only
npm run test:security

# Performance tests (requires k6)
npm run test:perf

# Generate and open Allure report
npm run report
```

### 4. Flutter Tests

```bash
cd app
flutter test                    # All tests
flutter test test/unit/         # Unit tests only
flutter test test/widget/       # Widget tests only
```

---

## Allure Dashboard

After running tests, the HTML dashboard is at:

```
testing/reports/allure-report/index.html
```

Or serve it live:

```bash
cd testing
npm run allure:serve
```

---

## CI/CD

The GitHub Actions workflow (`.github/workflows/test.yml`) runs on every push to `main` or `develop`:

1. API & Security tests
2. Flutter unit/widget tests
3. Backend unit tests
4. Allure report generation → uploaded as artifact
5. Report published to GitHub Pages (main branch only)
6. Performance tests (main branch only)

### Required GitHub Secrets

| Secret | Description |
|--------|-------------|
| `API_BASE_URL` | Production API base URL |
| `TEST_AUTH_TOKEN` | JWT token for authenticated test requests |
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase anon key |

---

## Environment Configuration

Edit `testing/config/env.js` to adjust timeouts and URLs per environment.

Use `TEST_ENV=prod` to run against production (use with caution).

---

## Adding New Tests

1. Create a new file in the appropriate folder (`api/`, `security/`, etc.)
2. Follow the existing Mocha + Chai pattern
3. Use `testing/utils/request.js` for HTTP calls
4. Use `testing/data/` for test fixtures
5. Run `npm run test:all` to verify

---

## Performance Testing

```bash
# Run with default settings (localhost)
npm run test:perf

# Run against a specific URL
BASE_URL=https://api.yourapp.com k6 run performance/load-test.js
```

Thresholds (configured in `load-test.js`):
- 95th percentile response time < 500ms
- Error rate < 5%
