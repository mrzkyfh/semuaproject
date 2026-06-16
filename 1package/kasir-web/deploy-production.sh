#!/bin/bash

echo "🚀 Deploying to Cloudflare Pages (Production)"
echo ""
echo "📋 Checklist:"
echo "✓ Backend: https://omzetai-backend.mrzkyfh.workers.dev"
echo "✓ Frontend: https://kasirpos.pages.dev"
echo ""

# Build production
echo "📦 Building production..."
npm run build

if [ $? -ne 0 ]; then
  echo "❌ Build failed!"
  exit 1
fi

echo "✅ Build successful!"
echo ""

# Deploy to Cloudflare Pages
echo "🚀 Deploying to Cloudflare Pages..."
npx wrangler pages deploy out --project-name=kasirpos --commit-dirty=true

if [ $? -ne 0 ]; then
  echo "❌ Deploy failed!"
  exit 1
fi

echo ""
echo "✅ Deploy successful!"
echo ""
echo "⚠️  IMPORTANT: Set environment variables in Cloudflare Dashboard"
echo ""
echo "1. Go to: https://dash.cloudflare.com"
echo "2. Pages → kasirpos → Settings → Environment variables"
echo "3. Add these variables for Production:"
echo ""
echo "   NEXT_PUBLIC_API_URL = https://omzetai-backend.mrzkyfh.workers.dev"
echo "   NEXT_PUBLIC_SUPABASE_URL = https://voopuuoxocqxxysnhxzw.supabase.co"
echo "   NEXT_PUBLIC_SUPABASE_ANON_KEY = (copy from .env.production)"
echo "   NODE_VERSION = 20"
echo ""
echo "4. Save and Retry deployment"
echo ""
echo "🎯 After setting env vars, test at:"
echo "   https://kasirpos.pages.dev/ai-assistant"
echo ""
