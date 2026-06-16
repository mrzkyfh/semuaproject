# 🤖 AI Recommendations - Panduan Lengkap

Fitur AI yang menganalisis data penjualan dan memberikan rekomendasi bisnis secara otomatis.

## ✨ Fitur

### 1. **Analisis Bisnis Otomatis**
- Analisis performa penjualan (hari ini, 7 hari, 30 hari)
- Deteksi trend penjualan (naik/turun/stabil)
- Identifikasi produk terlaris
- Deteksi produk slow moving (tidak laku)
- Monitoring stok rendah
- Analisis metode pembayaran
- Identifikasi jam ramai

### 2. **Rekomendasi Promo**
AI memberikan ide promo konkret berdasarkan data:
- Bundle produk terlaris
- Flash sale untuk produk slow moving
- Happy hour di jam sepi
- Program loyalty
- Promo seasonal

### 3. **Strategi Peningkatan**
Saran praktis untuk meningkatkan penjualan:
- Optimasi produk terlaris
- Cross-selling strategy
- Upselling techniques
- Marketing recommendations
- Customer retention ideas

### 4. **Optimasi Stok**
Rekomendasi untuk manajemen inventory:
- Produk yang perlu restock
- Produk yang perlu dikurangi stoknya
- Prediksi kebutuhan stok
- Strategi untuk produk slow moving

### 5. **AI Chat Assistant**
Tanya jawab interaktif tentang bisnis:
- "Bagaimana performa penjualan saya?"
- "Produk apa yang harus saya promosikan?"
- "Bagaimana cara meningkatkan omset?"
- "Stok apa yang perlu saya perhatikan?"

## 🚀 Cara Menggunakan

### Akses Fitur AI

1. Buka menu **AI Assistant** di sidebar
2. Lihat panel **Rekomendasi AI** di sebelah kanan
3. Klik tombol refresh untuk update rekomendasi

### Chat dengan AI

1. Ketik pertanyaan di chat box
2. Atau gunakan quick prompts yang tersedia
3. AI akan menjawab berdasarkan data bisnis real-time

### Contoh Pertanyaan

**Analisis Performa:**
- "Bagaimana performa penjualan bulan ini?"
- "Apakah penjualan saya naik atau turun?"
- "Berapa rata-rata transaksi per hari?"

**Rekomendasi Promo:**
- "Promo apa yang cocok untuk minggu ini?"
- "Produk mana yang harus saya diskon?"
- "Bagaimana cara meningkatkan penjualan produk X?"

**Manajemen Stok:**
- "Produk apa yang perlu saya restock?"
- "Bagaimana dengan produk yang tidak laku?"
- "Stok mana yang perlu saya perhatikan?"

**Strategi Bisnis:**
- "Bagaimana cara meningkatkan omset?"
- "Apa yang harus saya lakukan untuk menarik lebih banyak pelanggan?"
- "Strategi apa yang cocok untuk bisnis saya?"

## 🔧 Setup

### Requirement

Fitur AI menggunakan **Cerebras AI API** (gratis untuk penggunaan wajar).

### Setup Cerebras API

1. **Daftar Cerebras** (jika belum punya akun)
   - Kunjungi: https://cerebras.ai
   - Daftar akun gratis
   - Dapatkan API key

2. **Set API Key di Backend**
   ```bash
   cd backend
   
   # Set API key
   wrangler secret put CEREBRAS_API_KEY
   # Paste API key, tekan Enter
   
   # Set model (optional)
   wrangler secret put CEREBRAS_MODEL
   # Ketik: llama-3.3-70b
   ```

3. **Update Local Development**
   Edit `backend/.dev.vars`:
   ```env
   CEREBRAS_API_KEY=your-api-key-here
   CEREBRAS_MODEL=llama-3.3-70b
   ```

4. **Deploy Backend**
   ```bash
   npm run deploy
   ```

### Fallback Mode

Jika Cerebras API tidak tersedia, sistem akan otomatis menggunakan **fallback mode** dengan rekomendasi berbasis rule-based analysis.

## 📊 Data yang Dianalisis

### Metrics Penjualan
- Total omset (hari ini, 7 hari, 30 hari)
- Jumlah transaksi
- Rata-rata nilai transaksi
- Trend penjualan (perbandingan periode)

### Analisis Produk
- Top 10 produk terlaris (berdasarkan qty dan revenue)
- Produk slow moving (tidak laku 30 hari)
- Produk dengan stok rendah
- Kategori produk terlaris

### Analisis Operasional
- Metode pembayaran favorit
- Jam ramai transaksi
- Frekuensi transaksi per produk

## 💡 Contoh Rekomendasi

### Rekomendasi Promo

```
💡 REKOMENDASI PROMO:

1. PAKET HEMAT: Bundle "Kopi Susu" (produk terlaris) dengan 
   "Roti Bakar", diskon 15% - potensi meningkatkan omset 20%

2. FLASH SALE: Diskon 25% untuk "Jus Alpukat" dan "Es Buah" 
   (slow moving) - habiskan stok sebelum expired

3. HAPPY HOUR: Diskon 10% jam 14:00-16:00 (jam sepi) untuk 
   semua minuman - ratakan traffic pelanggan

4. LOYALTY CARD: Beli 5 kopi gratis 1 - tingkatkan repeat 
   customer hingga 30%
```

### Strategi Peningkatan

```
📈 STRATEGI PENINGKATAN PENJUALAN:

1. FOKUS PRODUK TERLARIS
   - Pastikan "Kopi Susu" selalu ready
   - Buat variasi: Kopi Susu Gula Aren, Kopi Susu Pandan
   - Promosikan di Instagram/TikTok

2. CROSS-SELLING
   - Tawarkan "Roti Bakar" saat customer beli kopi
   - Bundle minuman + makanan dengan harga spesial
   - Potensi meningkatkan nilai transaksi 25%

3. UPSELLING
   - Tawarkan size large dengan tambah Rp 5.000
   - Add-on topping (boba, jelly) Rp 3.000
   - Estimasi meningkatkan revenue 15%

4. PROGRAM MEMBERSHIP
   - Kartu member Rp 50.000 dapat diskon 10% selamanya
   - Potensi 50 member = Rp 2.500.000 cash flow instant
```

### Optimasi Stok

```
📦 OPTIMASI STOK:

⚠️ SEGERA RESTOCK:
- Kopi Bubuk: 3 unit (min: 5) - produk terlaris!
- Gula Pasir: 5 kg (min: 10) - kebutuhan tinggi
- Susu UHT: 8 box (min: 15) - untuk kopi susu

🔄 KURANGI STOK:
- Jus Alpukat: 15 unit, tidak laku 30 hari
  → Buat promo flash sale atau bundle
- Es Buah: 10 porsi ready, jarang dipesan
  → Buat on-demand saja, jangan stock ready

💰 POTENSI PENGHEMATAN:
Dengan optimasi stok, bisa hemat Rp 500.000/bulan dari 
produk yang tidak perlu di-stock berlebihan.
```

## 🎯 Best Practices

### 1. **Check Rekomendasi Rutin**
- Cek setiap pagi sebelum buka toko
- Review setiap minggu untuk strategi jangka panjang
- Update setelah ada perubahan signifikan

### 2. **Implementasi Bertahap**
- Pilih 1-2 rekomendasi untuk dicoba dulu
- Monitor hasilnya selama 1-2 minggu
- Jika berhasil, implementasi rekomendasi lainnya

### 3. **Kombinasi dengan Intuisi**
- AI memberikan data-driven insights
- Kamu yang lebih tahu kondisi lapangan
- Gabungkan keduanya untuk hasil optimal

### 4. **Track Hasil**
- Catat promo/strategi yang diterapkan
- Monitor perubahan omset dan transaksi
- Evaluasi efektivitas setiap strategi

## 📈 Metrics untuk Evaluasi

### KPI yang Perlu Dimonitor

1. **Omset Harian**
   - Target: Naik 10-20% setelah implementasi
   - Monitor: Bandingkan dengan periode sebelumnya

2. **Jumlah Transaksi**
   - Target: Naik 15-25%
   - Monitor: Frekuensi transaksi per hari

3. **Rata-rata Nilai Transaksi**
   - Target: Naik 10-15% (dari cross-selling/upselling)
   - Monitor: Total omset / jumlah transaksi

4. **Produk Terlaris**
   - Target: Diversifikasi (tidak hanya 1-2 produk)
   - Monitor: Distribusi penjualan per produk

5. **Stok Efficiency**
   - Target: Kurangi produk slow moving 50%
   - Monitor: Turnover rate per produk

## 🔍 Troubleshooting

### Rekomendasi Tidak Muncul

**Penyebab:**
- Cerebras API key tidak di-set
- Backend tidak bisa akses Supabase
- Data transaksi masih kosong

**Solusi:**
1. Cek API key sudah di-set: `wrangler secret list`
2. Cek backend logs di Cloudflare Dashboard
3. Pastikan ada data transaksi minimal 1 minggu
4. **Sistem akan otomatis menggunakan fallback mode** jika AI tidak tersedia

### Error "Cerebras API error: Not Found"

**Penyebab:**
- Model name salah atau tidak tersedia
- API key tidak valid
- Endpoint Cerebras berubah

**Solusi:**
1. **Update model name** ke model yang tersedia:
   ```bash
   cd backend
   echo "llama3.1-70b" | wrangler secret put CEREBRAS_MODEL
   npm run deploy
   ```

2. **Cek API key valid**:
   - Login ke https://cerebras.ai
   - Generate API key baru jika perlu
   - Update secret: `wrangler secret put CEREBRAS_API_KEY`

3. **Gunakan fallback mode**:
   - Sistem otomatis fallback ke rule-based recommendations
   - Tetap memberikan rekomendasi yang berguna
   - Tidak perlu AI untuk fitur dasar

### Rekomendasi Kurang Relevan

**Penyebab:**
- Data transaksi masih sedikit
- Kategori produk tidak jelas
- Variasi produk terlalu sedikit

**Solusi:**
1. Tunggu hingga ada data minimal 2-4 minggu
2. Update kategori produk dengan benar
3. Tambah variasi produk

### AI Chat Tidak Merespon

**Penyebab:**
- Cerebras API limit tercapai
- Network error
- Backend down

**Solusi:**
1. Cek status Cerebras API
2. Tunggu beberapa menit dan coba lagi
3. **Sistem akan otomatis menggunakan fallback response**
4. Fallback response tetap memberikan jawaban berdasarkan data

## 💰 Biaya

### Cerebras AI
- **Free tier**: Cukup untuk bisnis kecil-menengah
- **Rate limit**: ~100 requests/hari (lebih dari cukup)
- **Alternatif**: Fallback mode (gratis, rule-based)

### Cloudflare Workers
- **Free tier**: 100.000 requests/hari
- **Biaya**: $0 untuk penggunaan normal

### Total
**100% GRATIS** untuk penggunaan normal!

## 📚 Resources

- [Cerebras AI Documentation](https://cerebras.ai/docs)
- [Cloudflare Workers Docs](https://developers.cloudflare.com/workers/)
- [Next.js Documentation](https://nextjs.org/docs)

## 🆘 Support

Jika ada masalah atau pertanyaan:
1. Cek dokumentasi ini
2. Lihat logs di Cloudflare Dashboard
3. Test dengan endpoint `/api/ai-insights` langsung

---

**Selamat menggunakan AI Recommendations!** 🚀

Dengan fitur ini, kamu punya konsultan bisnis 24/7 yang selalu siap memberikan rekomendasi berdasarkan data real-time.
