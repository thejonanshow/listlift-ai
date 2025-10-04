#!/bin/bash
# Deploy ListLift AI to production

set -e

echo "🚀 Deploying ListLift AI..."

# Check if build is ready
if [ ! -d "frontend" ]; then
  echo "❌ Frontend not built yet. Wait for agents to complete."
  exit 1
fi

# Deploy frontend to Vercel
echo "📦 Deploying frontend to Vercel..."
cd frontend
npx vercel --prod

# Deploy backend services
echo "🔧 Deploying backend services..."
# This would use Railway, Fly.io, or similar
echo "Backend deployment requires Railway CLI or similar"
echo "See docs/deployment/RAILWAY.md for instructions"

echo "✅ Deployment initiated!"
echo ""
echo "Frontend will be live at: https://listlift.vercel.app"
echo "Configure custom domain in Vercel dashboard"
