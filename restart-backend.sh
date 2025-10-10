#!/bin/bash

echo ""
echo "🔄 RESTARTING BACKEND WITH FRESH START"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Stop everything
./stop-backend.sh

echo ""
echo "⏳ Waiting 2 seconds for ports to release..."
sleep 2

echo ""
echo "🚀 Starting backend..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

cd backend-api

# Make sure dependencies are installed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
fi

# Start the backend
npm run dev
