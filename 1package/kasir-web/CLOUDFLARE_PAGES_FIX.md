# 🔧 Cloudflare Pages - Cache Error Fix

## Error

```
Error: Pages only supports files up to 25 MiB in size
cache/webpack/client-production/0.pack is 56 MiB in size
```

## Root Cause

Webpack cache file terlalu besar untuk Cloudflare Pages (limit 25 MB).

## Solutions

### Solution 1: Disable Webpack Cache (Recommended) ✅

Already implemented in latest commit:

**`next.config.mjs`**:
```javascript
webpack: (config, { isServer }) => {
  config.cache = false;
  return config;
},
```

**`package.json`**:
```json
"build": "rm -rf .next/cache && next build"
```

### Solution 2: Use Custom Build Command in Cloudflare

If Solution 1 doesn't work, set custom build command in Cloudflare Pages:

1. Go to Cloudflare Dashboard
2. Select your Pages project
3. Go to **Settings** > **Builds & deployments**
4. Set **Build command** to:
   ```bash
   rm -rf .next/cache cache && npm run build
   ```

### Solution 3: Deploy via Wrangler CLI

Deploy manually using Wrangler:

```bash
# Build locally
npm run build

# Deploy to Pages
npx wrangler pages deploy .next --project-name=kasirpos
```

### Solution 4: Use @cloudflare/next-on-pages

Alternative approach using Cloudflare's Next.js adapter:

```bash
# Install adapter
npm install --save-dev @cloudflare/next-on-pages

# Update package.json
"build": "npx @cloudflare/next-on-pages"

# Deploy
npx wrangler pages deploy .vercel/output/static --project-name=kasirpos
```

## Verification

### Check if fix worked:

1. Go to Cloudflare Dashboard
2. Navigate to **Deployments**
3. Check latest deployment status
4. Look for "Success" status
5. Visit: https://kasirpos.pages.dev

### If still failing:

Check build logs for:
- ✅ "Compiled successfully"
- ✅ "Finished"
- ❌ No "Error: Pages only supports files..."

## Current Configuration

### `.cfignore`
```
.next/cache/**
cache/**
*.log
node_modules
.git
backend/
```

### `next.config.mjs`
```javascript
webpack: (config, { isServer }) => {
  config.cache = false;
  return config;
}
```

### `package.json`
```json
"build": "rm -rf .next/cache && next build"
```

## Alternative: Deploy to Vercel Instead

If Cloudflare Pages continues to have issues, consider deploying to Vercel:

```bash
# Install Vercel CLI
npm install -g vercel

# Deploy
vercel --prod
```

Vercel has better Next.js support and no file size limits.

## Recommended Architecture

For best results with Cloudflare:

```
Frontend (Vercel) → Backend (Cloudflare Workers) → Database (Supabase)
```

OR

```
Frontend (Cloudflare Pages) → Backend (Cloudflare Workers) → Database (Supabase)
```

Both work, but Vercel has better Next.js integration.

## Status

- ✅ Backend: https://omzetai-backend.mrzkyfh.workers.dev (Working)
- ⏳ Frontend: https://kasirpos.pages.dev (Deploying with fix)

## Next Steps

1. Wait for auto-deployment to complete
2. Check deployment status in Cloudflare Dashboard
3. If successful, visit https://kasirpos.pages.dev
4. If still failing, try Solution 2 or 3

---

**Latest commit includes webpack cache fix. Deployment should work now!** 🚀
