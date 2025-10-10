#!/bin/bash

# Start All ListLift AI Services
echo "🚀 Starting all ListLift AI services..."

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check if environment file exists
if [ ! -f ".env" ]; then
    echo "❌ .env file not found. Please create it from env.development:"
    echo "   cp env.development .env"
    echo "   # Edit .env with your configuration"
    exit 1
fi

# Start services with Docker Compose
echo "📦 Starting services with Docker Compose..."
docker-compose up --build -d

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 15

# Check service health
echo "🔍 Checking service health..."

# Check database
if docker-compose exec -T postgres pg_isready -U listlift -d listlift_ai > /dev/null 2>&1; then
    echo "✅ Database is healthy"
else
    echo "❌ Database is not healthy"
fi

# Check Redis
if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
    echo "✅ Redis is healthy"
else
    echo "❌ Redis is not healthy"
fi

# Check upload service
if curl -s http://localhost:3001/health > /dev/null 2>&1; then
    echo "✅ Upload service is healthy"
else
    echo "⚠️  Upload service is starting up..."
fi

echo ""
echo "🎉 All services started!"
echo ""
echo "📊 Service URLs:"
echo "  🗄️  Database:     postgresql://listlift:listlift123@localhost:5432/listlift_ai"
echo "  🔴 Redis:        redis://localhost:6379"
echo "  📤 Upload:       http://localhost:3001"
echo "  👁️  Vision:       http://localhost:3003"
echo "  🧠 LLM:          http://localhost:3004"
echo "  🎭 Orchestrator: http://localhost:3005"
echo "  📋 Listing:      http://localhost:3006"
echo "  🌐 Frontend:     http://localhost:3000"
echo ""
echo "📊 Monitor with: docker-compose logs -f"
echo "🛑 Stop with:    docker-compose down"
echo "🧪 Test with:    ./test-full-system.sh"
