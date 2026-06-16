# 🔧 Chat Troubleshooting Guide

Panduan untuk mengatasi masalah pada fitur AI Chat.

## 🧪 Test Chat

Untuk debug masalah chat, gunakan test page:
```
https://kasirpos.pages.dev/test-chat
```

Test page ini akan menampilkan:
- API URL yang digunakan
- Request dan response detail
- Error messages
- Console logging

## 🔍 Common Issues

### 1. Chat Tidak Merespon

**Gejala:**
- Klik "Kirim" tapi tidak ada response
- Loading terus menerus
- Error di console

**Penyebab Umum:**
- CORS issue
- API URL salah
- Backend down
- Network error

**Solusi:**

#### A. Cek API URL
```javascript
// Di browser console
console.log(process.env.NEXT_PUBLIC_API_URL);
```

Harus menampilkan: `https://omzetai-backend.mrzkyfh.workers.dev`

Jika undefined atau salah:
1. Cek file `.env.production`
2. Rebuild: `npm run build`
3. Deploy ulang

#### B. Test Backend Langsung
```bash
curl -X POST "https://omzetai-backend.mrzkyfh.workers.dev/api/ai-chat" \
  -H "Content-Type: application/json" \
  -d '{"message":"test"}'
```

Jika error:
- Backend mungkin down
- Check Cloudflare Dashboard → Workers & Pages → omzetai-backend

#### C. Cek CORS
Buka browser console dan lihat error CORS.

Jika ada error CORS:
1. Cek `backend/src/index.js` - CORS configuration
2. Pastikan domain Cloudflare Pages ada di allowed origins
3. Deploy ulang backend

### 2. Response Format Error

**Gejala:**
- Error: "Invalid response format"
- Chat menampilkan error message

**Penyebab:**
- Backend return format berbeda
- API error tidak ter-handle

**Solusi:**

Cek response format di test page atau console:
```javascript
{
  "success": true,
  "answer": "...",
  "fallback": false  // optional
}
```

Jika format berbeda, update frontend code di `app/ai-assistant/page.js`.

### 3. Fallback Mode Tidak Bekerja

**Gejala:**
- Chat error meskipun backend berfungsi
- Tidak ada fallback response

**Penyebab:**
- Error handling tidak proper
- Cerebras API error tidak di-catch

**Solusi:**

Backend sudah implement fallback otomatis. Jika masih error:

1. **Cek backend logs**:
   - Cloudflare Dashboard → Workers & Pages → omzetai-backend → Logs
   - Lihat error message

2. **Test fallback langsung**:
   ```bash
   # Hapus CEREBRAS_API_KEY untuk force fallback
   cd backend
   wrangler secret delete CEREBRAS_API_KEY
   npm run deploy
   ```

3. **Restore API key**:
   ```bash
   wrangler secret put CEREBRAS_API_KEY
   npm run deploy
   ```

### 4. Environment Variables Tidak Terbaca

**Gejala:**
- API URL undefined
- Chat tidak tahu kemana request

**Penyebab:**
- Environment variables tidak di-set di Cloudflare Pages
- Build tidak include env vars

**Solusi:**

1. **Cek Cloudflare Pages Settings**:
   - Dashboard → Pages → kasirpos → Settings → Environment variables
   - Pastikan ada: `NEXT_PUBLIC_API_URL`

2. **Set environment variable**:
   ```
   Variable name: NEXT_PUBLIC_API_URL
   Value: https://omzetai-backend.mrzkyfh.workers.dev
   Environment: Production
   ```

3. **Rebuild dan deploy**:
   ```bash
   npm run build
   npx wrangler pages deploy out --project-name=kasirpos
   ```

## 🛠️ Debug Steps

### Step 1: Test Backend
```bash
node scripts/test-ai-chat.js
```

Jika gagal → masalah di backend.
Jika sukses → masalah di frontend.

### Step 2: Test di Browser
1. Buka: https://kasirpos.pages.dev/test-chat
2. Ketik pertanyaan
3. Klik "Test Chat"
4. Lihat response atau error

### Step 3: Check Console
1. Buka Developer Tools (F12)
2. Tab Console
3. Lihat error messages
4. Lihat network requests (tab Network)

### Step 4: Check Network
1. Developer Tools → Network tab
2. Filter: XHR
3. Klik request ke `/api/ai-chat`
4. Lihat:
   - Request headers
   - Request payload
   - Response headers
   - Response body

## 📋 Checklist

Sebelum report issue, pastikan:

- [ ] Backend berfungsi (test dengan curl)
- [ ] API URL benar di environment variables
- [ ] CORS configured dengan benar
- [ ] Browser console tidak ada error CORS
- [ ] Network request berhasil (status 200)
- [ ] Response format sesuai expected
- [ ] Test page berfungsi

## 🔧 Quick Fixes

### Fix 1: Rebuild Everything
```bash
# Backend
cd backend
npm run deploy

# Frontend
cd ..
npm run build
npx wrangler pages deploy out --project-name=kasirpos
```

### Fix 2: Clear Cache
```bash
# Clear Next.js cache
rm -rf .next

# Rebuild
npm run build
```

### Fix 3: Force Fallback Mode
```bash
# Hapus Cerebras API key untuk test fallback
cd backend
wrangler secret delete CEREBRAS_API_KEY
npm run deploy
```

## 📞 Support

Jika masih bermasalah setelah mengikuti guide ini:

1. **Collect Information**:
   - Screenshot error di console
   - Network request/response
   - Backend logs dari Cloudflare Dashboard

2. **Test Page Results**:
   - Screenshot dari /test-chat
   - Copy response JSON

3. **Environment Info**:
   - Browser dan version
   - Device (desktop/mobile)
   - Network (WiFi/mobile data)

## 🎯 Expected Behavior

**Normal Flow:**
1. User ketik pertanyaan
2. Frontend kirim POST ke `/api/ai-chat`
3. Backend analyze data
4. Backend return response (AI atau fallback)
5. Frontend tampilkan answer
6. User lihat response

**Response Time:**
- Fallback mode: 1-3 detik
- AI mode: 3-10 detik

**Response Format:**
```json
{
  "success": true,
  "answer": "Berdasarkan data:\n\n...",
  "fallback": false
}
```

---

**Semoga membantu!** 🚀

Jika chat masih tidak berfungsi setelah troubleshooting, gunakan test page untuk debug lebih lanjut.
