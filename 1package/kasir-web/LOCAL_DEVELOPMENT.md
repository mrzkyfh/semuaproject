# 🛠️ Local Development Guide

## Prerequisites

- Node.js 20+
- npm 10+
- Git

## Setup

### 1. Clone Repository

```bash
git clone https://github.com/mrzkyfh/kasirpos.git
cd kasirpos
```

### 2. Install Dependencies

```bash
# Install frontend dependencies
npm install

# Install backend dependencies
cd backend
npm install
cd ..
```

### 3. Configure Environment Variables

#### Frontend (`.env.local`)

Create `.env.local` in root directory:

```env
NEXT_PUBLIC_SUPABASE_URL=https://voopuuoxocqxxysnhxzw.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key

# Backend API URL
# For local development, use local Workers dev server
NEXT_PUBLIC_API_URL=http://localhost:8787

# For production, use deployed Workers
# NEXT_PUBLIC_API_URL=https://omzetai-backend.mrzkyfh.workers.dev

CEREBRAS_API_KEY=your-cerebras-api-key
CEREBRAS_MODEL=llama-3.3-70b
```

#### Backend (`backend/.dev.vars`)

Create `backend/.dev.vars`:

```env
SUPABASE_URL=https://voopuuoxocqxxysnhxzw.supabase.co
SUPABASE_ANON_KEY=your-supabase-anon-key
```

**Note**: `.dev.vars` is gitignored for security. Never commit this file!

## Running Development Servers

### Option 1: Run Both Servers with One Command (Easiest)

```bash
npm run dev:all
```

This will start both frontend and backend servers automatically.
- Backend: `http://localhost:8787`
- Frontend: `http://localhost:3000`

Press `Ctrl+C` to stop both servers.

### Option 2: Run Servers Separately

Open 2 terminal windows:

**Terminal 1 - Backend (Cloudflare Workers)**:
```bash
npm run dev:backend
# or
cd backend
npm run dev
```
Backend will run on: `http://localhost:8787`

**Terminal 2 - Frontend (Next.js)**:
```bash
npm run dev
```
Frontend will run on: `http://localhost:3000`

### Option 3: Use Production Backend

If you don't want to run backend locally, update `.env.local`:

```env
# Use deployed Workers instead of local
NEXT_PUBLIC_API_URL=https://omzetai-backend.mrzkyfh.workers.dev
```

Then just run frontend:
```bash
npm run dev
```

## Testing

### Test Backend API

```bash
# Health check
curl http://localhost:8787

# Get products
curl http://localhost:8787/api/products

# Get dashboard
curl http://localhost:8787/api/dashboard
```

### Test Frontend

1. Open browser: `http://localhost:3000`
2. Open DevTools (F12) > Network tab
3. Navigate to different pages
4. Check API calls go to `localhost:8787` or deployed Workers

## Project Structure

```
kasirpos/
├── app/                      # Next.js pages
│   ├── kasir/               # POS page
│   ├── produk/              # Products page
│   ├── laporan/             # Reports page
│   ├── riwayat/             # History page
│   └── ...
├── backend/                  # Backend (Workers)
│   ├── src/index.js         # API endpoints
│   ├── .dev.vars            # Local env vars (gitignored)
│   ├── package.json
│   └── wrangler.toml
├── components/               # React components
├── lib/
│   └── api.js               # API helper
├── .env.local               # Frontend env vars (gitignored)
└── package.json
```

## Available Scripts

### Frontend

```bash
npm run dev          # Start dev server
npm run build        # Build for production
npm run start        # Start production server
npm run lint         # Run linter
```

### Backend

```bash
cd backend
npm run dev          # Start local Workers dev server
npm run deploy       # Deploy to Cloudflare Workers
```

## Common Issues

### Port 3000 already in use

Next.js will automatically use port 3001 if 3000 is busy.

### Backend API not responding

1. Check backend server is running: `curl http://localhost:8787`
2. Check `.dev.vars` file exists in `backend/` folder
3. Check environment variables are correct
4. Restart backend server

### CORS errors

CORS is configured in `backend/src/index.js`. Local development should work with `localhost:3000` and `localhost:3001`.

### API calls failing

1. Check `NEXT_PUBLIC_API_URL` in `.env.local`
2. Check backend server is running
3. Check browser console for errors
4. Check Network tab in DevTools

## Database Setup

### Using Supabase

1. Create account at https://supabase.com
2. Create new project
3. Run SQL from `supabase/schema.sql` in SQL Editor
4. Copy project URL and anon key to `.env.local` and `backend/.dev.vars`

### Tables

- `products` - Product catalog
- `transactions` - Transaction records
- `transaction_items` - Transaction line items
- `business_summary` - View for dashboard metrics

## Features

- ✅ POS (Point of Sale)
- ✅ Product Management
- ✅ Sales Reports
- ✅ Transaction History
- ✅ Dashboard Analytics
- ✅ Settings (Tax & Categories)
- ✅ AI Assistant (optional)

## Tech Stack

### Frontend
- Next.js 15
- React 18
- Zustand (state management)
- Recharts (charts)
- Lucide Icons

### Backend
- Cloudflare Workers
- Hono (web framework)
- Supabase Client

### Database
- Supabase (PostgreSQL)

## Development Tips

1. **Hot Reload**: Both servers support hot reload
2. **API Testing**: Use curl or Postman to test backend
3. **Browser DevTools**: Use Network tab to debug API calls
4. **Console Logs**: Check both terminal and browser console
5. **Environment Variables**: Restart servers after changing env vars

## Deployment

See `CLOUDFLARE_DEPLOYMENT.md` for deployment instructions.

## Support

- GitHub: https://github.com/mrzkyfh/kasirpos
- Issues: https://github.com/mrzkyfh/kasirpos/issues

## License

Private project
