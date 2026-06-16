// Environment configuration for test suite
// Switch between 'dev' and 'prod' via TEST_ENV environment variable

const environments = {
  dev: {
    baseUrl: 'http://localhost:3000',
    supabaseUrl: 'http://localhost:54321',
    supabaseKey: 'your-local-anon-key',
    aiApiUrl: 'http://localhost:8080/ai',
    timeout: 10000,
  },
  workers: {
    // Ganti dengan URL Cloudflare Workers kamu
    baseUrl: process.env.API_BASE_URL || 'https://omzetai-backend.mrzkyfh.workers.dev',
    supabaseUrl: process.env.SUPABASE_URL || '',
    supabaseKey: process.env.SUPABASE_ANON_KEY || '',
    aiApiUrl: process.env.AI_API_URL || '',
    timeout: 15000,
  },
  prod: {
    baseUrl: process.env.API_BASE_URL || 'https://api.yourapp.com',
    supabaseUrl: process.env.SUPABASE_URL || '',
    supabaseKey: process.env.SUPABASE_ANON_KEY || '',
    aiApiUrl: process.env.AI_API_URL || 'https://ai.yourapp.com',
    timeout: 30000,
  },
};

const env = process.env.TEST_ENV || 'dev';

if (!environments[env]) {
  throw new Error(`Unknown TEST_ENV: "${env}". Use "dev", "workers", or "prod".`);
}

module.exports = {
  env,
  config: environments[env],
};
