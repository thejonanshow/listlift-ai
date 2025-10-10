#!/bin/bash

echo ""
echo "🧪 COMPREHENSIVE API TEST WITH ROSE IMAGE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Test 1: Check if rose.jpg exists
echo "1️⃣ Checking for rose.jpg..."
if [ ! -f "rose.jpg" ]; then
    echo "   ❌ rose.jpg not found!"
    exit 1
fi
echo "   ✅ rose.jpg found"
echo ""

# Test 2: Check if backend is running
echo "2️⃣ Checking backend..."
if ! curl -s -f http://localhost:3001/health > /dev/null 2>&1; then
    echo "   ❌ Backend not running!"
    echo "   Start it with: cd backend-api && npm run dev"
    exit 1
fi
echo "   ✅ Backend is running"
echo ""

# Test 3: Check root redirect
echo "3️⃣ Testing root redirect..."
REDIRECT=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:3001/)
if [ "$REDIRECT" == "302" ] || [ "$REDIRECT" == "301" ]; then
    echo "   ✅ Root redirects (HTTP $REDIRECT)"
    LOCATION=$(curl -s -I http://localhost:3001/ | grep -i location | cut -d' ' -f2 | tr -d '\r')
    echo "   → Redirects to: $LOCATION"
else
    echo "   ❌ Root doesn't redirect (HTTP $REDIRECT)"
fi
echo ""

# Test 4: Upload the rose image
echo "4️⃣ Uploading rose.jpg..."
UPLOAD_RESPONSE=$(curl -s -X POST http://localhost:3001/upload \
  -F "image=@rose.jpg")

echo "   Response: $UPLOAD_RESPONSE"
echo ""

# Check if upload succeeded
if echo "$UPLOAD_RESPONSE" | jq -e '.success' > /dev/null 2>&1; then
    echo "   ✅ Upload successful"
    PRODUCT_ID=$(echo "$UPLOAD_RESPONSE" | jq -r '.product.id')
    IMAGE_URL=$(echo "$UPLOAD_RESPONSE" | jq -r '.product.image_url')
    echo "   Product ID: $PRODUCT_ID"
    echo "   Image URL: $IMAGE_URL"
else
    echo "   ❌ Upload failed!"
    exit 1
fi
echo ""

# Test 5: Wait for AI analysis
echo "5️⃣ Waiting for AI analysis (30 seconds)..."
for i in {1..30}; do
    sleep 1
    STATUS=$(curl -s http://localhost:3001/products/$PRODUCT_ID | jq -r '.product.status')
    echo -n "   [$i/30] Status: $STATUS"
    
    if [ "$STATUS" == "ready" ]; then
        echo " ✅"
        break
    elif [ "$STATUS" == "analyzing" ]; then
        echo " ⏳"
    else
        echo " 📤"
    fi
done
echo ""

# Test 6: Get final product details
echo "6️⃣ Fetching final product details..."
PRODUCT=$(curl -s http://localhost:3001/products/$PRODUCT_ID)
echo "$PRODUCT" | jq '.'
echo ""

# Test 7: Verify description contains "rose"
echo "7️⃣ Verifying AI analysis..."
TITLE=$(echo "$PRODUCT" | jq -r '.product.title')
DESCRIPTION=$(echo "$PRODUCT" | jq -r '.product.description')
PROVIDER=$(echo "$PRODUCT" | jq -r '.product.vision_provider')
LABELS=$(echo "$PRODUCT" | jq -r '.product.vision_labels')

echo "   Title: $TITLE"
echo "   Provider: $PROVIDER"
echo "   Labels: $LABELS"
echo ""
echo "   Description preview:"
echo "   $(echo "$DESCRIPTION" | cut -c1-100)..."
echo ""

# Check for "rose" in title or description (case insensitive)
if echo "$TITLE$DESCRIPTION" | grep -iq "rose\|flower\|plant"; then
    echo "   ✅ AI detected rose/flower content!"
else
    echo "   ❌ AI did NOT detect rose content!"
    echo ""
    echo "   Expected: Description mentioning 'rose' or 'flower'"
    echo "   Got: $DESCRIPTION"
    echo ""
    
    # Check if it's the fallback
    if [ "$TITLE" == "Product for Sale" ]; then
        echo "   ⚠️  USING FALLBACK - AI Analysis Failed!"
        echo ""
        echo "   Check backend logs for errors:"
        echo "   Look for messages about Google Vision or Claude API"
        exit 1
    fi
fi
echo ""

# Test 8: Check usage dashboard
echo "8️⃣ Checking usage dashboard..."
USAGE=$(curl -s http://localhost:3001/usage/json)
GV_USAGE=$(echo "$USAGE" | jq -r '.services.google_vision.current')
ANTHROPIC_USAGE=$(echo "$USAGE" | jq -r '.services.anthropic.current')

echo "   Google Vision calls: $GV_USAGE"
echo "   Anthropic calls: $ANTHROPIC_USAGE"

if [ "$GV_USAGE" -gt 0 ] && [ "$ANTHROPIC_USAGE" -gt 0 ]; then
    echo "   ✅ Both APIs were used!"
else
    echo "   ⚠️  Some APIs may not have been called"
    if [ "$GV_USAGE" -eq 0 ]; then
        echo "      - Google Vision not called"
    fi
    if [ "$ANTHROPIC_USAGE" -eq 0 ]; then
        echo "      - Anthropic not called"
    fi
fi
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ TEST COMPLETE"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "View full product at: http://localhost:3000"
echo "View usage dashboard: http://localhost:3001/usage"
echo ""
