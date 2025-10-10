#!/bin/bash

echo ""
echo "🔄 COMPLETE SYSTEM RESTART"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Kill everything
echo "1️⃣ Stopping all processes..."
lsof -ti:3001 | xargs kill -9 2>/dev/null
lsof -ti:3000 | xargs kill -9 2>/dev/null
pkill -f "tsx watch" 2>/dev/null
pkill -f "next-server" 2>/dev/null
sleep 2
echo "   ✅ All processes stopped"
echo ""

# Start backend
echo "2️⃣ Starting backend..."
cd backend-api
npm run dev > ../backend.log 2>&1 &
BACKEND_PID=$!
echo "   Backend PID: $BACKEND_PID"
sleep 5

# Check if backend started
if lsof -ti:3001 > /dev/null 2>&1; then
    echo "   ✅ Backend running on port 3001"
else
    echo "   ❌ Backend failed to start!"
    cat ../backend.log
    exit 1
fi

cd ..
echo ""

# Start frontend
echo "3️⃣ Starting frontend..."
cd app-frontend
npm run dev > ../frontend.log 2>&1 &
FRONTEND_PID=$!
echo "   Frontend PID: $FRONTEND_PID"
sleep 5

# Check if frontend started
if lsof -ti:3000 > /dev/null 2>&1; then
    echo "   ✅ Frontend running on port 3000"
else
    echo "   ❌ Frontend failed to start!"
    cat ../frontend.log
    exit 1
fi

cd ..
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ SYSTEM STARTED SUCCESSFULLY"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📡 Backend:  http://localhost:3001"
echo "🎨 Frontend: http://localhost:3000"
echo "📊 Usage:    http://localhost:3001/usage"
echo ""
echo "📝 View logs:"
echo "   Backend:  tail -f backend.log"
echo "   Frontend: tail -f frontend.log"
echo ""
echo "🧪 Testing upload now..."
sleep 2

# Test the system
curl -s http://localhost:3001/health | jq '.'

echo ""
echo "🎉 Ready to test! Open http://localhost:3000 and upload an image"
echo ""
echo "Watch logs with: tail -f backend.log"
echo ""
