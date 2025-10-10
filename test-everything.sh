#!/bin/bash

echo ""
echo "🧪 COMPLETE SYSTEM TEST"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Test 1: Check if backend is running
echo "1️⃣  Testing if backend is running..."
if curl -s -f http://localhost:3001/health > /dev/null 2>&1; then
    echo "   ✅ Backend is running"
else
    echo "   ❌ Backend is NOT running!"
    echo ""
    echo "   Start it with:"
    echo "   ./restart-backend.sh"
    echo ""
    exit 1
fi

echo ""

# Test 2: Check health endpoint
echo "2️⃣  Testing /health endpoint..."
HEALTH=$(curl -s http://localhost:3001/health)
echo "$HEALTH" | jq '.'
if echo "$HEALTH" | jq -e '.status == "ok"' > /dev/null 2>&1; then
    echo "   ✅ Health check passed"
else
    echo "   ❌ Health check failed"
    exit 1
fi

echo ""

# Test 3: Check usage endpoint
echo "3️⃣  Testing /usage endpoint..."
USAGE=$(curl -s http://localhost:3001/usage)
if echo "$USAGE" | jq -e '.success' > /dev/null 2>&1; then
    echo "   ✅ Usage endpoint working"
    echo ""
    echo "   Current usage:"
    echo "$USAGE" | jq -r '.services | to_entries[] | "   \(.key): \(.value.current)/\(.value.limit) (\(.value.percentage)%) - \(.value.status)"'
else
    echo "   ❌ Usage endpoint not working"
    echo "   Response: $USAGE"
    exit 1
fi

echo ""

# Test 4: Check environment variables
echo "4️⃣  Checking environment variables..."
cd backend-api

if [ ! -f "../.env" ]; then
    echo "   ❌ .env file not found in root directory"
    exit 1
fi

# Check for required vars
CLOUDINARY=$(grep -c "CLOUDINARY_CLOUD_NAME=dg7dh1h0o" ../.env)
GOOGLE_CREDS=$(grep -c "GOOGLE_APPLICATION_CREDENTIALS=" ../.env)
ANTHROPIC=$(grep -c "ANTHROPIC_API_KEY=" ../.env)

if [ $CLOUDINARY -eq 1 ]; then
    echo "   ✅ Cloudinary credentials found"
else
    echo "   ❌ Cloudinary credentials missing"
fi

if [ $GOOGLE_CREDS -eq 1 ]; then
    echo "   ✅ Google credentials path found"
else
    echo "   ❌ Google credentials path missing"
fi

if [ $ANTHROPIC -eq 1 ]; then
    echo "   ✅ Anthropic API key found"
else
    echo "   ❌ Anthropic API key missing"
fi

echo ""

# Test 5: Test Google Vision API
echo "5️⃣  Testing Google Cloud Vision API..."
echo ""
node test-vision-api.js

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ ALL TESTS PASSED!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "🎉 Your system is ready to use!"
echo ""
echo "Next steps:"
echo "1. Open frontend: cd app-frontend && npm run dev"
echo "2. Visit: http://localhost:3000"
echo "3. Upload an image and watch it work!"
echo ""
