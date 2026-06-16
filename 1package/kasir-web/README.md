# 🏪 OmzetAi - Smart POS System

Modern Point of Sale system dengan AI assistant, built with Next.js dan Cloudflare Workers.

## ✨ Features

- 💰 **POS (Kasir)** - Point of sale dengan keranjang belanja
- 📦 **Manajemen Produk** - CRUD produk dengan kategori
- 📊 **Dashboard** - Metrics dan analytics real-time
- 📈 **Laporan Penjualan** - Reports dengan filter tanggal
- 📜 **Riwayat Transaksi** - History lengkap transaksi
- ⚙️ **Pengaturan** - Konfigurasi tax dan kategori custom
- 🤖 **AI Assistant** - Chat dengan AI untuk insights (optional)
- 📱 **Laporan Harian Telegram** - Laporan otomatis ke Telegram setiap hari (100% gratis)
- 🎯 **AI Recommendations** - Rekomendasi promo dan strategi bisnis otomatis berbasis data

## 🏗️ Architecture

```
User
  ↓
Cloudflare Pages (Frontend - Next.js)
  ↓
Cloudflare Workers (Backend API - Hono)
  ↓
Supabase (Database - PostgreSQL)
```

## 🚀 Quick Start

### Prerequisites

- Node.js 20+
- npm 10+
- Supabase account (free tier)

### 1. Clone & Install

```bash
git clone https://github.com/mrzkyfh/kasirpos.git
cd kasirpos
npm install
cd backend && npm install && cd ..
```

### 2. Setup Environment

Create `.env.local`:
```env
NEXT_PUBLIC_SUPABASE_URL=your-supabase-url
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-supabase-key
NEXT_PUBLIC_API_URL=http://localhost:8787
```

Create `backend/.dev.vars`:
```env
SUPABASE_URL=your-supabase-url
SUPABASE_ANON_KEY=your-supabase-key
```

### 3. Setup Database

1. Create Supabase project
2. Run SQL from `supabase/schema.sql`

### 4. Run Development

**Option 1: Run both servers with one command**
```bash
npm run dev:all
```

**Option 2: Run separately**
```bash
# Terminal 1 - Backend
npm run dev:backend

# Terminal 2 - Frontend
npm run dev
```

Open: `http://localhost:3000`

## 📚 Documentation

- **[Local Development Guide](LOCAL_DEVELOPMENT.md)** - Setup dan development
- **[Cloudflare Deployment](CLOUDFLARE_DEPLOYMENT.md)** - Deploy ke production
- **[Telegram Daily Report Setup](TELEGRAM_SETUP.md)** - Setup laporan harian otomatis
- **[AI Recommendations Guide](AI_RECOMMENDATIONS.md)** - Panduan fitur AI rekomendasi bisnis
- **[API Documentation](API_DOCS.md)** - API endpoints

## 🛠️ Tech Stack

### Frontend
- **Next.js 15** - React framework
- **React 18** - UI library
- **Zustand** - State management
- **Recharts** - Charts & graphs
- **Lucide Icons** - Icon library
- **React Hot Toast** - Notifications

### Backend
- **Cloudflare Workers** - Serverless compute
- **Hono** - Web framework
- **Supabase Client** - Database client

### Database
- **Supabase** - PostgreSQL database
- **Row Level Security** - Data security

## 📦 Project Structure

```
kasirpos/
├── app/                      # Next.js pages
│   ├── kasir/               # POS page
│   ├── produk/              # Products management
│   ├── laporan/             # Sales reports
│   ├── riwayat/             # Transaction history
│   ├── pengaturan/          # Settings
│   └── page.js              # Dashboard
├── backend/                  # Backend API
│   ├── src/index.js         # API endpoints
│   ├── .dev.vars            # Local env (gitignored)
│   └── wrangler.toml        # Workers config
├── components/               # React components
├── lib/                      # Utilities
│   ├── api.js               # API helper
│   ├── supabase.js          # Supabase client
│   └── demo-data.js         # Demo data
├── stores/                   # Zustand stores
├── supabase/                 # Database schema
└── dev.sh                    # Dev script
```

## 🧪 Available Scripts

```bash
npm run dev              # Start frontend only
npm run dev:backend      # Start backend only
npm run dev:all          # Start both servers
npm run build            # Build for production
npm run build:cf         # Build for Cloudflare
npm run start            # Start production server
npm run lint             # Run linter
```

## 🌐 Deployment

### Backend (Cloudflare Workers)

```bash
cd backend
npm run deploy
```

### Frontend (Cloudflare Pages)

1. Go to Cloudflare Dashboard
2. Create new Pages project
3. Connect to GitHub
4. Set build command: `npm run build`
5. Set build output: `.next`
6. Add environment variables
7. Deploy!

See [CLOUDFLARE_DEPLOYMENT.md](CLOUDFLARE_DEPLOYMENT.md) for details.

## 🔧 Configuration

### Environment Variables

#### Frontend (`.env.local`)
```env
NEXT_PUBLIC_SUPABASE_URL=        # Supabase project URL
NEXT_PUBLIC_SUPABASE_ANON_KEY=   # Supabase anon key
NEXT_PUBLIC_API_URL=             # Backend API URL
CEREBRAS_API_KEY=                # AI API key (optional)
CEREBRAS_MODEL=                  # AI model (optional)
```

#### Backend (`backend/.dev.vars`)
```env
SUPABASE_URL=                    # Supabase project URL
SUPABASE_ANON_KEY=               # Supabase anon key
```

## 🐛 Troubleshooting

### "Load failed" error
- Make sure backend is running: `npm run dev:backend`
- Check `NEXT_PUBLIC_API_URL` in `.env.local`

### Port already in use
- Kill process: `lsof -ti:3000 | xargs kill -9`
- Or use different port: `PORT=3001 npm run dev`

### Backend not connecting to Supabase
- Check `backend/.dev.vars` exists
- Verify Supabase credentials
- Restart backend server

## 📝 License

Private project

## 👨‍💻 Author

Muhammad Rizky

## 🔗 Links

- **Live Demo**: (coming soon)
- **Backend API**: https://omzetai-backend.mrzkyfh.workers.dev
- **GitHub**: https://github.com/mrzkyfh/kasirpos

---

Made with ❤️ using Next.js and Cloudflare
