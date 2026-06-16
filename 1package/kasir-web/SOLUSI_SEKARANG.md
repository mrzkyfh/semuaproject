# 🔥 SOLUSI ERROR: "Failed to load resource"

## ❌ Error yang Kamu Alami

```
Access to fetch at 'http://localhost:8787/api/ai-insights' 
from origin 'https://kasirpos.pages.dev' has been blocked by CORS policy
```

**Artinya:** Production site mencoba akses localhost (tidak bisa!)

---

## ✅ SOLUSI 2 LANGKAH

### LANGKAH 1: Deploy Ulang (1 menit)

Jalankan script ini di terminal:

```bash
./deploy-production.sh
```

Atau manual:
```bash
npm run build
npx wrangler pages deploy out --project-name=kasirpos --commit-dirty=true
```

**Tunggu sampai selesai** (2-3 menit)

---

### LANGKAH 2: Set Environment Variables (3 menit)

Ini **WAJIB** dilakukan, kalau tidak production tetap error!

#### 2.1 Login Cloudflare
```
https://dash.cloudflare.com
```

#### 2.2 Buka Settings
```
Pages → kasirpos → Settings → Environment variables
```

#### 2.3 Add 4 Variables

Klik **"Add variable"** untuk setiap variable:

**Variable 1:**
```
Name: NEXT_PUBLIC_API_URL
Value: https://omzetai-backend.mrzkyfh.workers.dev
Environment: Production ✓
```

**Variable 2:**
```
Name: NEXT_PUBLIC_SUPABASE_URL
Value: https://voopuuoxocqxxysnhxzw.supabase.co
Environment: Production ✓
```

**Variable 3:**
```
Name: NEXT_PUBLIC_SUPABASE_ANON_KEY
Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA
Environment: Production ✓
```

**Variable 4:**
```
Name: NODE_VERSION
Value: 20
Environment: Production ✓
```

#### 2.4 Save & Redeploy
1. Klik **"Save"**
2. Kembali ke tab **"Deployments"**
3. Klik **"Retry deployment"** pada deployment terakhir
4. Tunggu 2-3 menit

---

## ✅ VERIFIKASI

Setelah deployment selesai:

### 1. Buka Production Site
```
https://kasirpos.pages.dev/ai-assistant
```

### 2. Buka Console (F12)
Seharusnya muncul:
```
🔧 API Base URL: https://omzetai-backend.mrzkyfh.workers.dev
```

Kalau masih muncul `http://localhost:8787` → Env vars belum ter-set!

### 3. Test AI Chat
- Ketik: "Bagaimana performa penjualan saya?"
- Klik "Kirim"
- Seharusnya dapat jawaban ✅

### 4. Check Network Tab
- Buka Network tab (F12)
- Filter: XHR
- Seharusnya ada request ke: `https://omzetai-backend.mrzkyfh.workers.dev/api/ai-chat`
- Status: 200 OK ✅

---

## 🎯 KENAPA HARUS 2 LANGKAH?

**Langkah 1 (Deploy):**
- Update code dengan fallback URL yang benar
- Build production baru

**Langkah 2 (Set Env Vars):**
- Cloudflare Pages perlu env vars di dashboard
- File `.env.production` tidak otomatis ter-upload
- Env vars di dashboard akan inject saat build

**Tanpa Langkah 2, production akan pakai fallback URL!**

---

## 🆘 TROUBLESHOOTING

### Masih error setelah deploy?

**Check 1: Env vars sudah di-set?**
```
Dashboard → Pages → kasirpos → Settings → Environment variables
```
Pastikan ada 4 variables untuk **Production** environment.

**Check 2: Sudah redeploy setelah set env vars?**
Env vars hanya apply setelah redeploy!

**Check 3: Hard refresh browser**
```
Ctrl+Shift+R (Windows)
Cmd+Shift+R (Mac)
```

**Check 4: Clear browser cache**
```
Settings → Privacy → Clear browsing data
```

### Masih muncul localhost di console?

Berarti env vars belum ter-set atau belum redeploy.

**Solusi:**
1. Double check env vars di dashboard
2. Pastikan pilih environment: **Production** (bukan Preview)
3. Redeploy lagi
4. Tunggu 5 menit untuk propagate
5. Hard refresh browser

---

## 📸 Screenshot Guide

### Step 1: Environment Variables
![Env Vars](https://i.imgur.com/example1.png)

Seharusnya terlihat seperti ini:
```
┌─────────────────────────────────────────────────────────┐
│ Environment variables                                   │
├─────────────────────────────────────────────────────────┤
│ Production                                              │
│                                                         │
│ NEXT_PUBLIC_API_URL                                     │
│ https://omzetai-backend.mrzkyfh.workers.dev             │
│                                                         │
│ NEXT_PUBLIC_SUPABASE_URL                                │
│ https://voopuuoxocqxxysnhxzw.supabase.co                │
│                                                         │
│ NEXT_PUBLIC_SUPABASE_ANON_KEY                           │
│ eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...                 │
│                                                         │
│ NODE_VERSION                                            │
│ 20                                                      │
└─────────────────────────────────────────────────────────┘
```

---

## 🎉 SETELAH SELESAI

Semua fitur akan berfungsi:
- ✅ Dashboard menampilkan data
- ✅ Kasir bisa checkout
- ✅ AI Assistant bisa chat
- ✅ Rekomendasi AI muncul
- ✅ Tidak ada error CORS
- ✅ Tidak ada error "Failed to fetch"

---

## 📞 Masih Butuh Bantuan?

Kalau masih error setelah ikuti 2 langkah di atas:

1. **Screenshot console error** (F12 → Console)
2. **Screenshot network tab** (F12 → Network → XHR)
3. **Screenshot env vars** di Cloudflare Dashboard
4. Share screenshot tersebut

---

**Sekarang jalankan `./deploy-production.sh` dan set env vars!** 🚀
