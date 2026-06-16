# Setup Laporan Harian ke Telegram

Panduan lengkap untuk mengaktifkan fitur laporan harian otomatis ke Telegram.

## 🎯 Fitur

- Laporan otomatis setiap hari jam **06:00 WIB**
- Ringkasan penjualan harian (omset, transaksi, rata-rata)
- Daftar produk terlaris
- Peringatan stok rendah
- **100% GRATIS** - tidak ada biaya berlangganan

## 📋 Langkah Setup

### 1. Buat Bot Telegram

1. Buka Telegram dan cari **@BotFather**
2. Kirim perintah `/newbot`
3. Ikuti instruksi:
   - Masukkan nama bot (contoh: `OmzetAi Report Bot`)
   - Masukkan username bot (harus diakhiri dengan `bot`, contoh: `omzetai_report_bot`)
4. Simpan **token** yang diberikan (format: `1234567890:ABCdefGHIjklMNOpqrsTUVwxyz`)

### 2. Dapatkan Chat ID

Ada 2 cara untuk mendapatkan Chat ID:

#### Cara A: Menggunakan Browser (Mudah)

1. Start chat dengan bot kamu (klik link yang diberikan @BotFather)
2. Kirim pesan apa saja ke bot (contoh: `/start`)
3. Buka browser dan akses URL ini (ganti `<TOKEN>` dengan token bot kamu):
   ```
   https://api.telegram.org/bot<TOKEN>/getUpdates
   ```
4. Cari bagian `"chat":{"id":123456789}` - angka tersebut adalah Chat ID kamu
5. Simpan Chat ID tersebut

#### Cara B: Menggunakan Bot Lain (Lebih Mudah)

1. Cari bot **@userinfobot** di Telegram
2. Start chat dan bot akan langsung memberikan Chat ID kamu
3. Simpan Chat ID tersebut

### 3. Set Secrets di Cloudflare Workers

Buka terminal di folder `backend/` dan jalankan perintah berikut:

```bash
cd backend

# Set Telegram Bot Token
wrangler secret put TELEGRAM_BOT_TOKEN
# Paste token dari @BotFather, lalu tekan Enter

# Set Telegram Chat ID
wrangler secret put TELEGRAM_CHAT_ID
# Paste Chat ID kamu, lalu tekan Enter
```

### 4. Deploy Backend

Deploy backend dengan perubahan terbaru:

```bash
cd backend
npm run deploy
```

## ✅ Verifikasi Setup

### Test Manual (Opsional)

Untuk test apakah bot sudah berfungsi, kamu bisa trigger manual dengan:

```bash
cd backend
wrangler dev
```

Lalu buka browser dan akses:
```
http://localhost:8787/test-telegram
```

### Tunggu Cron Trigger

Laporan akan otomatis dikirim setiap hari jam **06:00 WIB** (23:00 UTC).

Kamu bisa cek log di Cloudflare Dashboard:
1. Buka https://dash.cloudflare.com
2. Pilih Workers & Pages
3. Klik `omzetai-backend`
4. Lihat tab "Logs"

## 📱 Contoh Laporan

```
📊 LAPORAN HARIAN OMZETAI
📅 Jumat, 1 Mei 2026
━━━━━━━━━━━━━━━━━━━━

💰 RINGKASAN PENJUALAN
• Total Omset: Rp 2.450.000
• Total Transaksi: 15x
• Rata-rata: Rp 163.333
• Metode Terbanyak: QRIS

🔥 PRODUK TERLARIS
1. Kopi Susu - 12x (Rp 180.000)
2. Nasi Goreng - 8x (Rp 160.000)
3. Es Teh Manis - 15x (Rp 75.000)

⚠️ STOK RENDAH
• Gula Pasir: 5 unit (min: 10)
• Kopi Bubuk: 3 unit (min: 5)

━━━━━━━━━━━━━━━━━━━━
🤖 Laporan otomatis dari OmzetAi
🌐 Buka Dashboard
```

## 🔧 Troubleshooting

### Bot tidak mengirim pesan

1. **Cek secrets sudah benar:**
   ```bash
   cd backend
   wrangler secret list
   ```
   Pastikan `TELEGRAM_BOT_TOKEN` dan `TELEGRAM_CHAT_ID` ada di list.

2. **Cek cron trigger aktif:**
   - Buka Cloudflare Dashboard
   - Pilih Workers & Pages → omzetai-backend
   - Tab "Triggers" → pastikan cron `0 23 * * *` ada

3. **Cek logs untuk error:**
   - Buka Cloudflare Dashboard
   - Workers & Pages → omzetai-backend → Logs
   - Lihat apakah ada error saat cron trigger

4. **Test manual dengan curl:**
   ```bash
   curl -X POST "https://api.telegram.org/bot<TOKEN>/sendMessage" \
     -H "Content-Type: application/json" \
     -d '{"chat_id":"<CHAT_ID>","text":"Test message"}'
   ```

### Chat ID tidak ditemukan

- Pastikan kamu sudah **start chat** dengan bot (kirim `/start`)
- Gunakan @userinfobot untuk mendapatkan Chat ID dengan mudah
- Chat ID bisa berupa angka positif atau negatif (untuk grup)

### Laporan tidak sesuai timezone

Cron trigger menggunakan UTC. Untuk WIB (UTC+7):
- 06:00 WIB = 23:00 UTC (hari sebelumnya)
- Cron: `0 23 * * *`

Untuk mengubah jam laporan, edit `backend/wrangler.toml`:
```toml
[triggers]
crons = ["0 23 * * *"]  # Ganti sesuai kebutuhan
```

Format cron: `menit jam hari bulan hari_dalam_minggu`

## 🎨 Kustomisasi

### Ubah Format Laporan

Edit file `backend/src/telegram-report.js` di fungsi `formatTelegramMessage()`.

### Ubah Jadwal Laporan

Edit `backend/wrangler.toml`:
```toml
[triggers]
crons = [
  "0 23 * * *",  # 06:00 WIB (pagi)
  "0 11 * * *"   # 18:00 WIB (sore) - tambahan
]
```

### Kirim ke Multiple Chat

Ubah `TELEGRAM_CHAT_ID` menjadi array di `telegram-report.js` dan loop untuk setiap chat.

## 💡 Tips

1. **Simpan token dan chat ID dengan aman** - jangan commit ke Git
2. **Test dulu di development** sebelum deploy ke production
3. **Monitor logs** di Cloudflare Dashboard untuk memastikan laporan terkirim
4. **Gunakan grup Telegram** jika ingin laporan diterima banyak orang (dapatkan grup chat ID)

## 📚 Referensi

- [Telegram Bot API Documentation](https://core.telegram.org/bots/api)
- [Cloudflare Workers Cron Triggers](https://developers.cloudflare.com/workers/configuration/cron-triggers/)
- [Wrangler CLI Documentation](https://developers.cloudflare.com/workers/wrangler/)

---

**Selamat! Laporan harian otomatis sudah siap.** 🎉
