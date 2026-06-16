# 🌐 Cloudflare Pages Setup Guide

## Current Status

- ✅ **Backend**: https://omzetai-backend.mrzkyfh.workers.dev (Working)
- ⏳ **Frontend**: https://kasirpos.pages.dev (Needs configuration)

## Problem

Frontend deployed tapi blank/tidak muncul apa-apa karena:
1. Environment variables belum di-set
2. Build mungkin gagal

## Solution: Set Environment Variables

### Step 1: Go to Cloudflare Dashboard

1. Open: https://dash.cloudflare.com
2. Navigate to: **Workers & Pages**
3. Click on your Pages project: **kasirpos**

### Step 2: Go to Settings

1. Click **Settings** tab
2. Click **Environment variables** in the left sidebar

### Step 3: Add Environment Variables

Add these variables for **Production**:

```
Variable Name: NEXT_PUBLIC_API_URL
Value: https://omzetai-backend.mrzkyfh.workers.dev
```

```
Variable Name: NEXT_PUBLIC_SUPABASE_URL
Value: https://voopuuoxocqxxysnhxzw.supabase.co
```

```
Variable Name: NEXT_PUBLIC_SUPABASE_ANON_KEY
Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA
```

```
Variable Name: NODE_VERSION
Value: 20
```

**Important**: Make sure to select **Production** environment for each variable!

### Step 4: Redeploy

After adding environment variables:

1. Go to **Deployments** tab
2. Click the **three dots (...)** on the latest deployment
3. Click **Retry deployment** or **Redeploy**

OR

Just push a new commit to trigger auto-deployment:
```bash
git commit --allow-empty -m "Trigger redeploy"
git push origin main
```

## Check Build Logs

### If site is still blank:

1. Go to **Deployments** tab
2. Click on the latest deployment
3. Check **Build logs** for errors

### Common Build Errors:

#### Error: "cache/webpack too large"
Already fixed with `.cfignore` file.

#### Error: "Module not found"
Run locally first to ensure build works:
```bash
npm run build
```

#### Error: "Environment variable not found"
Make sure all environment variables are set in Cloudflare Dashboard.

## Verify Deployment

### After successful deployment:

1. Visit: https://kasirpos.pages.dev
2. You should see the dashboard
3. Check browser console (F12) for errors
4. Verify API calls go to: `https://omzetai-backend.mrzkyfh.workers.dev`

### Test Features:

- ✓ Dashboard loads
- ✓ Kasir (POS) works
- ✓ Products can be added/edited
- ✓ Reports show data
- ✓ Transaction history displays

## Troubleshooting

### Site shows blank page

**Check 1: Environment Variables**
- Go to Settings > Environment variables
- Verify all 4 variables are set
- Make sure they're set for **Production** environment

**Check 2: Build Logs**
- Go to Deployments > Latest deployment
- Check for build errors
- Look for "Build failed" or error messages

**Check 3: Browser Console**
- Open site: https://kasirpos.pages.dev
- Press F12 to open DevTools
- Check Console tab for errors
- Check Network tab for failed requests

### API calls failing

**Check 1: Backend is running**
```bash
curl https://omzetai-backend.mrzkyfh.workers.dev
```
Should return: `{"status":"ok",...}`

**Check 2: CORS**
Backend should allow requests from `kasirpos.pages.dev`.
Check `backend/src/index.js` CORS configuration.

**Check 3: Environment Variable**
Verify `NEXT_PUBLIC_API_URL` is set correctly in Cloudflare Pages.

### Build fails

**Check 1: Build locally**
```bash
npm run build
```
If it fails locally, fix errors first.

**Check 2: Node version**
Make sure `NODE_VERSION=20` is set in environment variables.

**Check 3: Dependencies**
All dependencies should be in `package.json`.

## Custom Domain (Optional)

### To add custom domain:

1. Go to **Custom domains** tab
2. Click **Set up a custom domain**
3. Enter your domain (e.g., `pos.yourdomain.com`)
4. Follow DNS configuration instructions
5. Wait for SSL certificate (automatic)

## Environment Variables Reference

| Variable | Value | Required |
|----------|-------|----------|
| `NEXT_PUBLIC_API_URL` | `https://omzetai-backend.mrzkyfh.workers.dev` | ✅ Yes |
| `NEXT_PUBLIC_SUPABASE_URL` | Your Supabase URL | ✅ Yes |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Your Supabase anon key | ✅ Yes |
| `NODE_VERSION` | `20` | ✅ Yes |

## Build Configuration

| Setting | Value |
|---------|-------|
| Build command | `npm run build` |
| Build output directory | `.next` |
| Root directory | (leave empty) |
| Node version | 20 |

## Next Steps

1. ✅ Set environment variables in Cloudflare Dashboard
2. ✅ Redeploy the site
3. ✅ Check build logs for errors
4. ✅ Test the deployed site
5. ✅ Verify all features work

## Support

If you're still having issues:

1. Check build logs in Cloudflare Dashboard
2. Check browser console for errors
3. Verify backend is accessible
4. Make sure all environment variables are set

## URLs

- **Frontend**: https://kasirpos.pages.dev
- **Backend**: https://omzetai-backend.mrzkyfh.workers.dev
- **Cloudflare Dashboard**: https://dash.cloudflare.com
- **GitHub Repo**: https://github.com/mrzkyfh/kasirpos

---

**After setting environment variables and redeploying, your site should work!** 🚀
