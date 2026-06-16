// Mocha configuration
// Docs: https://mochajs.org/#-config-path

module.exports = {
  timeout: 15000,
  reporter: 'allure-mocha',
  reporterOptions: {
    // Allure results directory (relative to testing/)
    resultsDir: 'reports/allure-results',
  },
  // Run files matching these patterns
  spec: [
    'api/**/*.test.js',
    'security/**/*.test.js',
    'ui/**/*.test.js',
  ],
  // Fail fast on first error (set to false for full run)
  bail: false,
  // Show full stack traces
  fullTrace: true,
};
