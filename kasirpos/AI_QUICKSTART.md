# 🤖 AI Recommendations - Quick Start

Aktifkan fitur AI rekomendasi bisnis dalam 3 menit!

## ✅ Sudah Aktif!

Fitur AI sudah **otomatis aktif** dan bisa langsung digunakan! 🎉

## 🚀 Cara Menggunakan

### 1️⃣ Buka AI Assistant

1. Klik menu **AI Assistant** di sidebar
2. Lihat panel **Rekomendasi AI** di sebelah kanan
3. Rekomendasi akan otomatis muncul berdasarkan data penjualan

### 2️⃣ Chat dengan AI

Tanya apa saja tentang bisnis kamu:

**Quick Prompts:**
- 📊 Performa Penjualan
- 🔥 Produk untuk Promo
- 💰 Tingkatkan Omset
- 📦 Cek Stok

**Atau ketik pertanyaan sendiri:**
- "Bagaimana performa penjualan minggu ini?"
- "Promo apa yang cocok untuk produk slow moving?"
- "Bagaimana cara meningkatkan omset?"

### 3️⃣ Lihat Rekomendasi

Panel kanan menampilkan:
- 📈 **Performa Bisnis** - Omset dan trend
- 🔥 **Produk Terlaris** - Top 5 produk
- ⚠️ **Perhatian Stok** - Stok rendah & slow moving
- 💡 **Rekomendasi** - Saran promo dan strategi

## 🎯 Fitur Utama

### Analisis Otomatis
- Trend penjualan (naik/turun/stabil)
- Produk terlaris dan slow moving
- Stok yang perlu perhatian
- Metode pembayaran favorit

### Rekomendasi Promo
- Bundle produk terlaris
- Flash sale produk slow moving
- Happy hour di jam sepi
- Program loyalty

### Strategi Bisnis
- Cara meningkatkan omset
- Cross-selling & upselling
- Optimasi stok
- Marketing recommendations

## 🔧 Mode AI

### Mode Saat Ini: **Fallback Mode (Aktif & Berfungsi!)**

Sistem menggunakan **rule-based analysis** yang sudah cukup powerful untuk memberikan rekomendasi berdasarkan data real-time.

**Keuntungan Fallback Mode:**
- ✅ Tidak perlu setup tambahan
- ✅ Tidak ada biaya
- ✅ Rekomendasi tetap akurat berdasarkan data
- ✅ Response cepat dan reliable
- ✅ Tidak ada rate limit

### Upgrade ke AI Mode (Opsional)

Untuk rekomendasi yang lebih natural dan conversational, aktifkan Cerebras AI:

**Langkah Setup:**

1. **Daftar Cerebras** (gratis)
   - Kunjungi: https://cerebras.ai
   - Daftar dan dapatkan API key

2. **Set API Key**
   ```bash
   cd backend
   
   # Set API key
   wrangler secret put CEREBRAS_API_KEY
   # Paste API key
   
   # Set model
   echo "llama3.1-70b" | wrangler secret put CEREBRAS_MODEL
   
   # Deploy
   npm run deploy
   ```

**Benefit AI Mode:**
- Rekomendasi lebih natural dan personal
- Analisis lebih mendalam
- Chat lebih interaktif
- Insight lebih spesifik

**Tapi Fallback Mode sudah bagus!** Tidak wajib upgrade.

## 💡 Tips Penggunaan

### 1. Check Rutin
- Cek rekomendasi setiap pagi
- Klik refresh untuk update data terbaru

### 2. Implementasi Bertahap
- Pilih 1-2 rekomendasi untuk dicoba
- Monitor hasilnya 1-2 minggu
- Lanjutkan yang berhasil

### 3. Kombinasi Data + Intuisi
- AI berikan insight dari data
- Kamu yang tahu kondisi lapangan
- Gabungkan keduanya!

## 📊 Contoh Rekomendasi

```
💡 REKOMENDASI PROMO:

1. PAKET HEMAT: Bundle "Kopi Susu" dengan produk lain, 
   diskon 10-15%

2. FLASH SALE: Diskon 20-30% untuk produk slow moving

3. HAPPY HOUR: Diskon 10% di jam sepi untuk meratakan 
   traffic

4. LOYALTY PROGRAM: Beli 5 gratis 1 untuk produk pilihan
```

## 🎉 Selesai!

Fitur AI sudah siap digunakan. Buka **AI Assistant** dan mulai dapatkan rekomendasi!

## 📖 Dokumentasi Lengkap

Untuk panduan detail, lihat [AI_RECOMMENDATIONS.md](AI_RECOMMENDATIONS.md)

---

**Selamat menggunakan AI Recommendations!** 🚀
