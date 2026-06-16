#!/bin/bash

# Development script to run both frontend and backend

echo "🚀 Starting OmzetAi Development Servers..."
echo ""

# Check if backend/.dev.vars exists
if [ ! -f "backend/.dev.vars" ]; then
    echo "❌ Error: backend/.dev.vars not found!"
    echo "Please create backend/.dev.vars with your Supabase credentials."
    echo ""
    echo "Example:"
    echo "SUPABASE_URL=https://your-project.supabase.co"
    echo "SUPABASE_ANON_KEY=your-anon-key"
    exit 1
fi

# Check if .env.local exists
if [ ! -f ".env.local" ]; then
    echo "❌ Error: .env.local not found!"
    echo "Please create .env.local with your configuration."
    exit 1
fi

echo "✅ Configuration files found"
echo ""

# Function to cleanup on exit
cleanup() {
    echo ""
    echo "🛑 Stopping servers..."
    kill $BACKEND_PID $FRONTEND_PID 2>/dev/null
    exit
}

trap cleanup EXIT INT TERM

# Start backend
echo "🔧 Starting Backend (Cloudflare Workers)..."
cd backend
npm run dev &
BACKEND_PID=$!
cd ..

# Wait for backend to start
sleep 3

# Start frontend
echo "⚡ Starting Frontend (Next.js)..."
npm run dev &
FRONTEND_PID=$!

echo ""
echo "✨ Development servers started!"
echo ""
echo "📍 Frontend: http://localhost:3000"
echo "📍 Backend:  http://localhost:8787"
echo ""
echo "Press Ctrl+C to stop both servers"
echo ""

# Wait for both processes
wait
