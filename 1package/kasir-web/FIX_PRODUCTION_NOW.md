# 🚨 URGENT FIX - Production Site Error

## ❌ Error yang Terjadi

```
Access to fetch at 'http://localhost:8787/api/ai-insights' 
from origin 'https://kasirpos.pages.dev' has been blocked by CORS policy
```

## 🔍 Root Cause

Production site (`https://kasirpos.pages.dev`) mencoba akses `http://localhost:8787` karena:
- Environment variables **BELUM DI-SET** di Cloudflare Pages Dashboard
- Jadi `process.env.NEXT_PUBLIC_API_URL` = `undefined`
- Fallback ke hardcoded URL yang salah

## ✅ SOLUSI SEKARANG

### Option 1: Set Environment Variables (RECOMMENDED)

**Langkah cepat:**

1. **Login Cloudflare Dashboard**
   ```
   https://dash.cloudflare.com
   ```

2. **Buka Project Settings**
   ```
   Pages → kasirpos → Settings → Environment variables
   ```

3. **Add Variable (Klik "Add variable")**
   
   **PENTING: Hanya perlu 1 variable ini dulu untuk fix error:**
   ```
   Name: NEXT_PUBLIC_API_URL
   Value: https://omzetai-backend.mrzkyfh.workers.dev
   Environment: Production ✓
   ```

4. **Save & Redeploy**
   - Klik **Save**
   - Kembali ke tab **Deployments**
   - Klik **Retry deployment**
   - Tunggu 2-3 menit

5. **Test**
   - Refresh https://kasirpos.pages.dev
   - Hard refresh: Ctrl+Shift+R (Windows) atau Cmd+Shift+R (Mac)
   - Seharusnya sudah bisa!

### Option 2: Fix Hardcoded Fallback (QUICK TEMPORARY FIX)

Jika tidak bisa akses Cloudflare Dashboard sekarang, saya bisa fix fallback URL:

```javascript
// Di lib/api.js, ubah fallback dari localhost ke production
const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'https://omzetai-backend.mrzkyfh.workers.dev';
```

Tapi ini hanya temporary, tetap harus set env vars di dashboard untuk production yang proper.

---

## 🎯 Mana yang Kamu Pilih?

**A. Set env vars di Cloudflare Dashboard** (5 menit, permanent fix)
**B. Fix hardcoded fallback dulu** (1 menit, temporary fix)

Kalau pilih **A**, ikuti langkah di atas.
Kalau pilih **B**, saya akan fix code sekarang.

---

## 📋 Complete Environment Variables (Set Semua Sekalian)

Kalau mau set semua sekaligus (recommended):

```
Variable 1:
Name: NEXT_PUBLIC_API_URL
Value: https://omzetai-backend.mrzkyfh.workers.dev
Environment: Production

Variable 2:
Name: NEXT_PUBLIC_SUPABASE_URL
Value: https://voopuuoxocqxxysnhxzw.supabase.co
Environment: Production

Variable 3:
Name: NEXT_PUBLIC_SUPABASE_ANON_KEY
Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA
Environment: Production

Variable 4:
Name: NODE_VERSION
Value: 20
Environment: Production
```

---

## ⚡ Super Quick Fix (Deploy Ulang dengan Env Vars)

Atau deploy ulang dari terminal dengan env vars:

```bash
# Build production
npm run build

# Deploy
npx wrangler pages deploy out --project-name=kasirpos --commit-dirty=true
```

Tapi tetap harus set env vars di dashboard setelah deploy.

---

## 🆘 Kalau Masih Bingung

Bilang aja:
- **"fix fallback dulu"** → Saya fix code sekarang (temporary)
- **"set env vars"** → Saya kasih panduan lebih detail
- **"deploy ulang"** → Saya bantu deploy dari terminal

---

**Pilih mana? A atau B?** 🤔
