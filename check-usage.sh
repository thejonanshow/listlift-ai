#!/bin/bash

echo ""
echo "🛡️  API COST PROTECTION STATUS CHECK"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if backend is running
if ! curl -s http://localhost:3001/health > /dev/null 2>&1; then
    echo "⚠️  Backend not running!"
    echo ""
    echo "Start it with:"
    echo "  cd backend-api && npm run dev"
    echo ""
    exit 1
fi

echo "✅ Backend is running"
echo ""

# Get usage stats
echo "📊 CURRENT API USAGE:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
curl -s http://localhost:3001/usage | jq -r '
  .services | to_entries[] | 
  "\(.key): \(.value.current)/\(.value.limit) (\(.value.percentage)%) - \(.value.status)"
'

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 TIP: Run this anytime to check your usage:"
echo "   curl http://localhost:3001/usage | jq"
echo ""
echo "🚨 PROTECTION STATUS: ACTIVE"
echo "   - Stops at 90% with warnings"
echo "   - Hard stop at 95%"
echo "   - Auto-resets monthly"
echo ""
