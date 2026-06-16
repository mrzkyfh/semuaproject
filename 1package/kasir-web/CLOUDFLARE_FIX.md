# 🔧 Fix Cloudflare Pages Deployment

## ❌ Error: File Size Limit

```
Error: Pages only supports files up to 25 MiB in size
cache/webpack/client-production/0.pack is 56.4 MiB in size
```

## ✅ Solusi: Update Build Output Directory

Di **Cloudflare Pages Dashboard**, ubah build configuration:

### **Build Settings:**

```
Framework preset: Next.js
Build command: npm run build
Build output directory: .next/static    ← UBAH INI!
Root directory: (kosongkan)
```

### **Atau gunakan custom build command:**

```
Build command: npm run build && rm -rf .next/cache
Build output directory: .next
```

---

## 🎯 Alternatif: Gunakan @cloudflare/next-on-pages

Untuk Next.js App Router dengan API routes di Cloudflare Pages, gunakan adapter:

### 1. Install adapter:
```bash
npm install --save-dev @cloudflare/next-on-pages
```

### 2. Update package.json:
```json
{
  "scripts": {
    "pages:build": "npx @cloudflare/next-on-pages",
    "pages:dev": "npx @cloudflare/next-on-pages --watch",
    "pages:deploy": "npm run pages:build && wrangler pages deploy .vercel/output/static"
  }
}
```

### 3. Update Cloudflare build settings:
```
Build command: npm run pages:build
Build output directory: .vercel/output/static
```

---

## 🚀 Quick Fix (Recommended)

**Di Cloudflare Pages Dashboard:**

1. **Settings** → **Builds & deployments**
2. **Edit configuration**
3. Ubah **Build output directory** ke: `.next/static`
4. **Save**
5. **Retry deployment**

Ini akan exclude cache folder yang terlalu besar.

---

## 📝 Catatan

Cloudflare Pages memiliki limit:
- ✅ Max file size: **25 MB**
- ✅ Max files: **20,000**
- ✅ Max deployment size: **25 MB per file**

Cache webpack biasanya > 25 MB, jadi harus di-exclude.
