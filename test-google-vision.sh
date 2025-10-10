#!/bin/bash

# Quick test script for Google Cloud Vision API integration
# Run: ./test-google-vision.sh

echo ""
echo "🧪 Testing Google Cloud Vision API Integration"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo "❌ Error: .env file not found!"
    echo "   Make sure you're running this from the project root"
    exit 1
fi

# Check if API key is set
if ! grep -q "GOOGLE_CLOUD_API_KEY=" .env; then
    echo "❌ Error: GOOGLE_CLOUD_API_KEY not found in .env"
    echo "   Add: GOOGLE_CLOUD_API_KEY=your-key-here"
    exit 1
fi

echo "✅ .env file found"
echo "✅ GOOGLE_CLOUD_API_KEY is set"
echo ""

# Check if backend dependencies are installed
if [ ! -d "backend-api/node_modules" ]; then
    echo "📦 Installing backend dependencies..."
    cd backend-api
    npm install
    cd ..
    echo ""
fi

echo "🧪 Running Vision API test..."
echo ""

cd backend-api
node test-vision-api.js
TEST_RESULT=$?
cd ..

echo ""
if [ $TEST_RESULT -eq 0 ]; then
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ SUCCESS! Google Cloud Vision API is working"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Next steps:"
    echo "1. Start backend:  cd backend-api && npm run dev"
    echo "2. Start frontend: cd app-frontend && npm run dev"
    echo "3. Upload an image and watch the magic! 🎉"
    echo ""
else
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "❌ Test failed - see errors above"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo ""
    echo "Troubleshooting:"
    echo "1. Check your GOOGLE_CLOUD_API_KEY in .env"
    echo "2. Verify Vision API is enabled: https://console.cloud.google.com/apis/library/vision.googleapis.com"
    echo "3. See GOOGLE_VISION_SETUP.md for more help"
    echo ""
    exit 1
fi
