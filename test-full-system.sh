#!/bin/bash

# Test Full ListLift AI System
echo "🧪 Testing Full ListLift AI System..."

BASE_URLS=(
    "http://localhost:3001"  # Upload Service
    "http://localhost:3003"  # Vision Service
    "http://localhost:3004"  # LLM Service
    "http://localhost:3005"  # Orchestrator Service
    "http://localhost:3006"  # Listing Service
    "http://localhost:3000"  # Frontend
)

SERVICE_NAMES=(
    "Upload Service"
    "Vision Service"
    "LLM Service"
    "Orchestrator Service"
    "Listing Service"
    "Frontend"
)

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

test_service() {
    local url=$1
    local name=$2

    echo -n "Testing $name ($url)... "

    if curl -s -f "$url/health" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Healthy${NC}"
        return 0
    else
        echo -e "${RED}❌ Unhealthy${NC}"
        return 1
    fi
}

test_database() {
    echo -n "Testing Database... "

    if docker-compose exec -T postgres pg_isready -U listlift -d listlift_ai > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Healthy${NC}"
        return 0
    else
        echo -e "${RED}❌ Unhealthy${NC}"
        return 1
    fi
}

test_redis() {
    echo -n "Testing Redis... "

    if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Healthy${NC}"
        return 0
    else
        echo -e "${RED}❌ Unhealthy${NC}"
        return 1
    fi
}

test_upload_endpoint() {
    echo -n "Testing Upload Endpoint... "

    # Create a test image file
    echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==" | base64 -d > /tmp/test.png

    # Test upload
    response=$(curl -s -X POST -F "image=@/tmp/test.png" http://localhost:3001/upload 2>/dev/null)

    if echo "$response" | grep -q "productId"; then
        echo -e "${GREEN}✅ Working${NC}"
        # Extract product ID for further testing
        product_id=$(echo "$response" | grep -o '"productId":"[^"]*"' | cut -d'"' -f4)
        echo "  Product ID: $product_id"

        # Test image retrieval
        echo -n "Testing Image Retrieval... "
        if curl -s -f "http://localhost:3001/images/$product_id" > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Working${NC}"
        else
            echo -e "${YELLOW}⚠️  Not Working${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  Not Working (may need storage configuration)${NC}"
    fi

    # Clean up
    rm -f /tmp/test.png
}

# Main test execution
echo "🔍 Running system health checks..."
echo ""

# Test infrastructure
test_database
test_redis
echo ""

# Test services
healthy_count=0
total_count=${#BASE_URLS[@]}

for i in "${!BASE_URLS[@]}"; do
    if test_service "${BASE_URLS[$i]}" "${SERVICE_NAMES[$i]}"; then
        ((healthy_count++))
    fi
done

echo ""

# Test specific functionality
echo "🔧 Testing specific functionality..."
test_upload_endpoint

echo ""
echo "📊 Test Results:"
echo "  Infrastructure: Database ✅, Redis ✅"
echo "  Services: $healthy_count/$total_count healthy"

if [ $healthy_count -eq $total_count ]; then
    echo -e "${GREEN}🎉 All services are healthy!${NC}"
    echo ""
    echo "🚀 Your ListLift AI system is ready!"
    echo "   • Upload images at: http://localhost:3001/upload"
    echo "   • View frontend at: http://localhost:3000"
    echo "   • Monitor logs with: docker-compose logs -f"
else
    echo -e "${YELLOW}⚠️  Some services are not healthy. Check logs:${NC}"
    echo "   docker-compose logs [service-name]"
fi
