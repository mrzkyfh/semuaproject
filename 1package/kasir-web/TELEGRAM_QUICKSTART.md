# 📱 Telegram Daily Report - Quick Start

Aktifkan laporan harian otomatis ke Telegram dalam 5 menit!

## 🚀 Setup Cepat

### 1️⃣ Buat Bot (2 menit)

1. Buka Telegram, cari **@BotFather**
2. Kirim: `/newbot`
3. Ikuti instruksi untuk nama dan username bot
4. **Simpan token** yang diberikan

### 2️⃣ Dapatkan Chat ID (1 menit)

**Cara Termudah:**
1. Cari **@userinfobot** di Telegram
2. Start chat
3. Bot akan kirim Chat ID kamu
4. **Simpan Chat ID**

### 3️⃣ Set Secrets (1 menit)

```bash
cd backend

# Set token bot
wrangler secret put TELEGRAM_BOT_TOKEN
# Paste token, tekan Enter

# Set chat ID
wrangler secret put TELEGRAM_CHAT_ID
# Paste chat ID, tekan Enter
```

### 4️⃣ Deploy (1 menit)

```bash
npm run deploy
```

## ✅ Selesai!

Laporan akan otomatis dikirim setiap hari jam **06:00 WIB**.

## 🧪 Test Sekarang

Buka browser dan akses:
```
https://omzetai-backend.mrzkyfh.workers.dev/test-telegram
```

Bot akan langsung kirim laporan hari ini!

## 📖 Dokumentasi Lengkap

Lihat [TELEGRAM_SETUP.md](TELEGRAM_SETUP.md) untuk:
- Troubleshooting
- Kustomisasi format laporan
- Ubah jadwal pengiriman
- Kirim ke multiple chat

## 💡 Tips

- Token dan Chat ID **jangan** di-commit ke Git
- Test dulu dengan `/test-telegram` sebelum tunggu cron
- Monitor logs di Cloudflare Dashboard

---

**Butuh bantuan?** Baca dokumentasi lengkap di [TELEGRAM_SETUP.md](TELEGRAM_SETUP.md)
