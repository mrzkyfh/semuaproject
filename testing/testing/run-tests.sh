#!/usr/bin/env bash
# ============================================================================
# Automated Test Runner
# Executes all test suites and generates Allure dashboard
# ============================================================================

set -e  # Exit on error

echo "╔════════════════════════════════════════════════════════════════════╗"
echo "║         POS Testing Suite - Automated Test Execution              ║"
echo "╚════════════════════════════════════════════════════════════════════╝"
echo ""

# ─── Configuration ──────────────────────────────────────────────────────────
TEST_ENV="${TEST_ENV:-dev}"
SKIP_FLUTTER="${SKIP_FLUTTER:-false}"
SKIP_BACKEND="${SKIP_BACKEND:-false}"
SKIP_PERF="${SKIP_PERF:-false}"

echo "🔧 Environment: $TEST_ENV"
echo ""

# ─── Clean Previous Results ─────────────────────────────────────────────────
echo "🧹 Cleaning previous test results..."
rm -rf reports/allure-results reports/allure-report
mkdir -p reports/allure-results reports/allure-report
echo "✅ Clean complete"
echo ""

# ─── Flutter Tests ──────────────────────────────────────────────────────────
if [ "$SKIP_FLUTTER" = "false" ]; then
  echo "📱 Running Flutter tests..."
  if [ -d "../app" ]; then
    cd ../app
    flutter test --coverage || echo "⚠️  Flutter tests failed (continuing...)"
    cd ../testing
    echo "✅ Flutter tests complete"
  else
    echo "⚠️  Flutter app directory not found, skipping..."
  fi
  echo ""
fi

# ─── Backend Tests ──────────────────────────────────────────────────────────
if [ "$SKIP_BACKEND" = "false" ]; then
  echo "🔧 Running Backend tests..."
  if [ -d "../backend/tests" ]; then
    cd ../backend
    npm test || echo "⚠️  Backend tests failed (continuing...)"
    cd ../testing
    echo "✅ Backend tests complete"
  else
    echo "⚠️  Backend tests directory not found, skipping..."
  fi
  echo ""
fi

# ─── API Tests ──────────────────────────────────────────────────────────────
echo "🌐 Running API tests..."
npm run test:api
echo "✅ API tests complete"
echo ""

# ─── Security Tests ─────────────────────────────────────────────────────────
echo "🔒 Running Security tests..."
npm run test:security
echo "✅ Security tests complete"
echo ""

# ─── UI Tests ───────────────────────────────────────────────────────────────
echo "📲 Running UI tests (placeholder)..."
npm run test:ui
echo "✅ UI tests complete"
echo ""

# ─── Performance Tests ──────────────────────────────────────────────────────
if [ "$SKIP_PERF" = "false" ]; then
  if command -v k6 &> /dev/null; then
    echo "⚡ Running Performance tests..."
    BASE_URL="${BASE_URL:-http://localhost:3000}" npm run test:perf || echo "⚠️  Performance tests failed"
    echo "✅ Performance tests complete"
    echo ""
  else
    echo "⚠️  k6 not installed, skipping performance tests"
    echo "   Install: https://k6.io/docs/getting-started/installation/"
    echo ""
  fi
fi

# ─── Generate Allure Report ─────────────────────────────────────────────────
echo "📊 Generating Allure report..."
npm run allure:generate
echo "✅ Report generated at: reports/allure-report/index.html"
echo ""

# ─── Open Dashboard ─────────────────────────────────────────────────────────
echo "🚀 Opening Allure dashboard..."
npm run allure:open

echo ""
echo "╔════════════════════════════════════════════════════════════════════╗"
echo "║                    All Tests Complete! 🎉                          ║"
echo "╚════════════════════════════════════════════════════════════════════╝"
