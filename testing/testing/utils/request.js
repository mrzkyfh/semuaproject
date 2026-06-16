// Reusable HTTP request helper for API tests
const axios = require('axios');
const { config } = require('../config/env');

const client = axios.create({
  baseURL: config.baseUrl,
  timeout: config.timeout,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Attach auth token if available
client.interceptors.request.use((req) => {
  const token = process.env.TEST_AUTH_TOKEN;
  if (token) {
    req.headers['Authorization'] = `Bearer ${token}`;
  }
  return req;
});

// Normalize errors so tests get consistent shape
client.interceptors.response.use(
  (res) => res,
  (err) => {
    if (err.response) return Promise.resolve(err.response);
    return Promise.reject(err);
  }
);

module.exports = client;
