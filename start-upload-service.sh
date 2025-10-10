#!/bin/bash

# Start Upload Service
echo "🚀 Starting Upload Service..."

cd agent-2-output-test/services/upload

# Check if .env exists
if [ ! -f .env ]; then
    echo "❌ .env file not found. Please copy env.example to .env and configure it:"
    echo "   cp ../../env.example .env"
    echo "   # Edit .env with your configuration"
    exit 1
fi

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
fi

# Build the service
echo "🔨 Building service..."
npm run build

# Start the service
echo "▶️  Starting service on port 3001..."
npm run dev
