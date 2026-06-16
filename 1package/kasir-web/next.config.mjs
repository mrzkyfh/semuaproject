/** @type {import('next').NextConfig} */
const nextConfig = {
  // Image optimization for Cloudflare
  images: {
    unoptimized: true,
  },
  
  // Static export for Cloudflare Pages (only in production)
  output: process.env.NODE_ENV === 'production' ? 'export' : undefined,
  
  // Disable webpack cache for Cloudflare Pages
  webpack: (config, { isServer }) => {
    if (process.env.NODE_ENV === 'production') {
      config.cache = false;
    }
    return config;
  },
  
  // Optimize for edge runtime
  experimental: {
    serverActions: {
      bodySizeLimit: '2mb',
    },
  },
};

export default nextConfig;
