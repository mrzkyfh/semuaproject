// Shared test helpers and assertion utilities

/**
 * Assert that a response has the expected HTTP status code.
 * Provides a clear message on failure.
 */
function assertStatus(response, expected) {
  if (response.status !== expected) {
    throw new Error(
      `Expected status ${expected} but got ${response.status}.\nBody: ${JSON.stringify(response.data, null, 2)}`
    );
  }
}

/**
 * Assert that an object contains all expected keys.
 */
function assertHasKeys(obj, keys) {
  const missing = keys.filter((k) => !(k in obj));
  if (missing.length > 0) {
    throw new Error(`Response missing keys: ${missing.join(', ')}`);
  }
}

/**
 * Generate a random email for test isolation.
 */
function randomEmail() {
  return `test_${Date.now()}@example.com`;
}

/**
 * Sleep for a given number of milliseconds (useful for async flows).
 */
function sleep(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

module.exports = { assertStatus, assertHasKeys, randomEmail, sleep };
