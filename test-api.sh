#!/bin/bash

# Test ListLift AI API endpoints
echo "🧪 Testing ListLift AI API..."

BASE_URL="http://localhost:3001"

# Test health endpoint
echo "1. Testing health endpoint..."
curl -s "$BASE_URL/health" | jq . || echo "Health check failed"

echo ""
echo "2. Testing upload endpoint (requires image file)..."
echo "   To test upload, run:"
echo "   curl -X POST -F 'image=@/path/to/your/image.jpg' $BASE_URL/upload"

echo ""
echo "3. Testing image retrieval..."
echo "   To test image retrieval, run:"
echo "   curl -s '$BASE_URL/images/PRODUCT_ID' | jq ."

echo ""
echo "✅ API test script complete!"
echo "📝 Make sure the upload service is running on port 3001"