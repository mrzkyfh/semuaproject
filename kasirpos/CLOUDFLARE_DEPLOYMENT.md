# 🚀 Cloudflare Deployment Guide

## Architecture

```
User
  ↓
Cloudflare Pages (Frontend - Next.js)
  ↓
Cloudflare Workers (Backend API - Hono)
  ↓
Supabase (Database - PostgreSQL)
```

## ✅ Backend (Already Deployed)

**URL**: https://omzetai-backend.mrzkyfh.workers.dev
**Status**: ✅ Working

Test backend:
```bash
curl https://omzetai-backend.mrzkyfh.workers.dev
```

## 🌐 Frontend Deployment (Cloudflare Pages)

### Option 1: Via Cloudflare Dashboard (Recommended)

1. **Go to Cloudflare Dashboard**
   - Visit: https://dash.cloudflare.com
   - Navigate to: **Workers & Pages** > **Create Application** > **Pages**

2. **Connect to GitHub**
   - Select your repository: `mrzkyfh/kasirpos`
   - Branch: `main`

3. **Build Configuration**
   ```
   Build command: npm run build
   Build output directory: .next
   Root directory: (leave empty)
   ```

4. **Environment Variables**
   Add these variables:
   ```
   NEXT_PUBLIC_API_URL = https://omzetai-backend.mrzkyfh.workers.dev
   NEXT_PUBLIC_SUPABASE_URL = https://voopuuoxocqxxysnhxzw.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY = eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA
   NODE_VERSION = 20
   ```

5. **Deploy**
   - Click **Save and Deploy**
   - Wait for build to complete
   - Your site will be available at: `https://omzetai-frontend.pages.dev`

### Option 2: Via Wrangler CLI

```bash
# Install Wrangler globally (if not installed)
npm install -g wrangler

# Login to Cloudflare
wrangler login

# Deploy to Pages
npx wrangler pages deploy .next --project-name=omzetai-frontend
```

## 🔧 Configuration Files

### `wrangler.toml` (Root)
```toml
name = "omzetai-frontend"
compatibility_date = "2024-01-01"
pages_build_output_dir = ".next"

[env.production.vars]
NEXT_PUBLIC_API_URL = "https://omzetai-backend.mrzkyfh.workers.dev"
```

### `.cfignore`
```
.next/cache/**
cache/**
*.log
node_modules
.git
.env.local
.env
backend/
.vercel/
scripts/
```

### `backend/wrangler.toml`
```toml
name = "omzetai-backend"
main = "src/index.js"
compatibility_date = "2024-01-01"
```

## 🧪 Testing

### Test Backend
```bash
# Health check
curl https://omzetai-backend.mrzkyfh.workers.dev

# Get products
curl https://omzetai-backend.mrzkyfh.workers.dev/api/products

# Get dashboard
curl https://omzetai-backend.mrzkyfh.workers.dev/api/dashboard
```

### Test Frontend
1. Visit your Cloudflare Pages URL
2. Open DevTools (F12) > Network tab
3. Navigate to different pages
4. Verify API calls go to Workers URL
5. Test all features:
   - ✓ Kasir (POS)
   - ✓ Produk (Products)
   - ✓ Laporan (Reports)
   - ✓ Riwayat (History)
   - ✓ Dashboard

## 🔄 Update Deployment

### Update Backend
```bash
cd backend
npm run deploy
```

### Update Frontend
Just push to GitHub:
```bash
git push origin main
```
Cloudflare Pages will auto-deploy.

## 📊 Benefits

1. **Fast**: Edge computing globally
2. **Free**: Generous free tier
3. **Scalable**: Handle millions of requests
4. **Simple**: All in one platform (Cloudflare)
5. **Reliable**: 99.9%+ uptime

## 🐛 Troubleshooting

### Build fails with cache error
The `.cfignore` file should exclude cache directories. Already configured.

### API calls fail
1. Check environment variable `NEXT_PUBLIC_API_URL` is set in Cloudflare Pages
2. Verify backend is accessible: `curl https://omzetai-backend.mrzkyfh.workers.dev`
3. Check CORS settings in `backend/src/index.js`

### Frontend not updating
1. Clear Cloudflare cache
2. Redeploy from dashboard
3. Check build logs for errors

## 📝 Current Status

- ✅ Backend deployed to Cloudflare Workers
- ✅ Frontend code ready for Cloudflare Pages
- ✅ API routes removed from Next.js
- ✅ All changes pushed to GitHub
- ⏳ Deploy frontend via Cloudflare Dashboard

## 🎯 Next Steps

1. Go to Cloudflare Dashboard
2. Create new Pages project
3. Connect to GitHub repo
4. Set environment variables
5. Deploy!

Your app will be live at: `https://omzetai-frontend.pages.dev` (or custom domain)

## 🔗 URLs

- **Backend**: https://omzetai-backend.mrzkyfh.workers.dev
- **Frontend**: (will be available after Pages deployment)
- **GitHub**: https://github.com/mrzkyfh/kasirpos
- **Cloudflare Dashboard**: https://dash.cloudflare.com
