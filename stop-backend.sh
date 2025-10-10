#!/bin/bash

echo ""
echo "🛑 Stopping ALL backend processes..."
echo ""

# Kill by port
echo "1. Checking port 3001..."
PORT_PIDS=$(lsof -ti:3001 2>/dev/null)
if [ ! -z "$PORT_PIDS" ]; then
    echo "   Found processes: $PORT_PIDS"
    echo "$PORT_PIDS" | xargs kill -9 2>/dev/null
    echo "   ✅ Killed processes on port 3001"
else
    echo "   ℹ️  No process on port 3001"
fi

# Kill by process name
echo ""
echo "2. Checking tsx watch processes..."
TSX_PIDS=$(pgrep -f "tsx watch" 2>/dev/null)
if [ ! -z "$TSX_PIDS" ]; then
    echo "   Found processes: $TSX_PIDS"
    echo "$TSX_PIDS" | xargs kill -9 2>/dev/null
    echo "   ✅ Killed tsx watch processes"
else
    echo "   ℹ️  No tsx watch processes"
fi

# Kill by node with listlift
echo ""
echo "3. Checking node processes running listlift..."
NODE_PIDS=$(pgrep -f "node.*listlift" 2>/dev/null)
if [ ! -z "$NODE_PIDS" ]; then
    echo "   Found processes: $NODE_PIDS"
    echo "$NODE_PIDS" | xargs kill -9 2>/dev/null
    echo "   ✅ Killed node listlift processes"
else
    echo "   ℹ️  No node listlift processes"
fi

# Wait a moment
sleep 1

# Verify port is free
echo ""
echo "4. Verifying port 3001 is free..."
if lsof -ti:3001 >/dev/null 2>&1; then
    echo "   ⚠️  Port 3001 still in use!"
    echo "   Trying one more time with sudo..."
    sudo lsof -ti:3001 | xargs sudo kill -9 2>/dev/null
else
    echo "   ✅ Port 3001 is free"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ All backend processes stopped"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
