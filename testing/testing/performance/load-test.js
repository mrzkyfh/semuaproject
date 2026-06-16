/**
 * Performance Test: API Load Simulation
 * Tool: k6 (https://k6.io)
 *
 * Simulates concurrent users hitting key endpoints.
 * Run with: k6 run testing/performance/load-test.js
 */

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// ─── Custom Metrics ───────────────────────────────────────────────────────────
const errorRate = new Rate('error_rate');
const loginDuration = new Trend('login_duration');
const txDuration = new Trend('transaction_duration');

// ─── Test Configuration ───────────────────────────────────────────────────────
export const options = {
  stages: [
    { duration: '30s', target: 10 },  // Ramp up to 10 users
    { duration: '1m',  target: 50 },  // Hold at 50 users
    { duration: '30s', target: 0 },   // Ramp down
  ],
  thresholds: {
    http_req_duration: ['p(95)<500'],  // 95% of requests under 500ms
    error_rate: ['rate<0.05'],         // Error rate below 5%
  },
};

const BASE_URL = __ENV.BASE_URL || 'http://localhost:3000';

const headers = { 'Content-Type': 'application/json' };

// ─── Main Virtual User Script ─────────────────────────────────────────────────
export default function () {
  // 1. Health check
  const healthRes = http.get(`${BASE_URL}/health`);
  check(healthRes, {
    'health: status 200': (r) => r.status === 200,
  });
  errorRate.add(healthRes.status !== 200);

  sleep(0.5);

  // 2. Login
  const loginStart = Date.now();
  const loginRes = http.post(
    `${BASE_URL}/auth/login`,
    JSON.stringify({ email: 'alice@posapp.dev', password: 'Test@1234' }),
    { headers }
  );
  loginDuration.add(Date.now() - loginStart);

  const loginOk = check(loginRes, {
    'login: status 200': (r) => r.status === 200,
    'login: has token': (r) => JSON.parse(r.body).token !== undefined,
  });
  errorRate.add(!loginOk);

  sleep(1);

  // 3. Fetch transactions (authenticated)
  if (loginOk) {
    const token = JSON.parse(loginRes.body).token;
    const authHeaders = { ...headers, Authorization: `Bearer ${token}` };

    const txStart = Date.now();
    const txRes = http.get(`${BASE_URL}/transactions`, { headers: authHeaders });
    txDuration.add(Date.now() - txStart);

    check(txRes, {
      'transactions: status 200': (r) => r.status === 200,
      'transactions: is array': (r) => Array.isArray(JSON.parse(r.body)),
    });
    errorRate.add(txRes.status !== 200);
  }

  sleep(1);
}
