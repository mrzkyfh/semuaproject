# ⚠️ Environment Variables Not Set in Cloudflare Pages

Frontend tidak bisa memanggil backend karena environment variables belum di-set di Cloudflare Pages Dashboard.

## 🔧 Cara Fix

### 1. Buka Cloudflare Pages Dashboard

1. Login ke https://dash.cloudflare.com
2. Pilih **Pages**
3. Klik project **kasirpos**
4. Klik tab **Settings**
5. Scroll ke **Environment variables**

### 2. Set Environment Variables

Tambahkan variable berikut untuk **Production**:

#### Variable 1: NEXT_PUBLIC_API_URL
```
Name: NEXT_PUBLIC_API_URL
Value: https://omzetai-backend.mrzkyfh.workers.dev
Environment: Production
```

#### Variable 2: NEXT_PUBLIC_SUPABASE_URL
```
Name: NEXT_PUBLIC_SUPABASE_URL
Value: https://voopuuoxocqxxysnhxzw.supabase.co
Environment: Production
```

#### Variable 3: NEXT_PUBLIC_SUPABASE_ANON_KEY
```
Name: NEXT_PUBLIC_SUPABASE_ANON_KEY
Value: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZvb3B1dW94b2NxeHh5c25oeHp3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc1NTI2MjAsImV4cCI6MjA5MzEyODYyMH0.iJ-t27vVl9jYX-PM7fSWTvfA-tG5W5zUj1BFOdkhCMA
Environment: Production
```

#### Variable 4: NODE_VERSION
```
Name: NODE_VERSION
Value: 20
Environment: Production
```

### 3. Redeploy

Setelah set environment variables:

1. Klik **Save**
2. Kembali ke tab **Deployments**
3. Klik **Retry deployment** pada deployment terakhir

ATAU deploy ulang dari terminal:

```bash
npm run build
npx wrangler pages deploy out --project-name=kasirpos --commit-dirty=true
```

### 4. Verify

Setelah deployment selesai:

1. Buka: https://kasirpos.pages.dev/ai-assistant
2. Buka Developer Tools (F12) → Console
3. Ketik: `console.log(process.env.NEXT_PUBLIC_API_URL)`
4. Seharusnya muncul: `https://omzetai-backend.mrzkyfh.workers.dev`

Atau cek di Network tab saat kirim chat, seharusnya ada request ke:
```
https://omzetai-backend.mrzkyfh.workers.dev/api/ai-chat
```

## 🎯 Quick Check

Buka browser console di https://kasirpos.pages.dev dan ketik:

```javascript
fetch('https://omzetai-backend.mrzkyfh.workers.dev/api/ai-chat', {
  method: 'POST',
  headers: {'Content-Type': 'application/json'},
  body: JSON.stringify({message: 'test'})
}).then(r => r.json()).then(console.log)
```

Jika berhasil, akan muncul response dengan data bisnis.

## 📸 Screenshot Guide

### Step 1: Settings
![Settings Tab](https://i.imgur.com/example1.png)

### Step 2: Environment Variables
![Add Variable](https://i.imgur.com/example2.png)

### Step 3: Set Values
![Set Values](https://i.imgur.com/example3.png)

## ⚡ Alternative: Deploy dengan Environment Variables

Jika tidak mau set manual di dashboard, bisa deploy dengan wrangler dan set env vars:

```bash
# Set environment variables
wrangler pages project create kasirpos --production-branch=main

# Deploy dengan env vars
npx wrangler pages deploy out \
  --project-name=kasirpos \
  --commit-dirty=true \
  --env production
```

Tapi cara paling mudah tetap set di dashboard.

## ✅ Checklist

- [ ] Login ke Cloudflare Dashboard
- [ ] Buka Pages → kasirpos → Settings
- [ ] Add NEXT_PUBLIC_API_URL
- [ ] Add NEXT_PUBLIC_SUPABASE_URL
- [ ] Add NEXT_PUBLIC_SUPABASE_ANON_KEY
- [ ] Add NODE_VERSION
- [ ] Save changes
- [ ] Retry deployment atau deploy ulang
- [ ] Test di browser
- [ ] Verify API calls di Network tab

## 🆘 Troubleshooting

### Masih tidak bisa setelah set env vars?

1. **Clear cache browser**
   - Hard refresh: Ctrl+Shift+R (Windows) atau Cmd+Shift+R (Mac)

2. **Check Network tab**
   - Buka Developer Tools → Network
   - Filter: XHR
   - Kirim chat
   - Lihat request ke mana

3. **Check Console**
   - Lihat error messages
   - Screenshot dan share

### Environment variables tidak muncul?

- Pastikan nama variable EXACT (case-sensitive)
- Pastikan pilih environment: **Production**
- Pastikan klik **Save**
- Tunggu beberapa menit untuk propagate
- Deploy ulang

---

**Setelah set environment variables, chat AI akan berfungsi dengan sempurna!** 🚀
