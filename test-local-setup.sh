#!/bin/bash

# Test Local Setup Script
# This script tests the local development environment

echo "╔═══════════════════════════════════════════════════╗"
echo "║        Testing Local Development Setup           ║"
echo "╚═══════════════════════════════════════════════════╝"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test functions
test_service() {
    local service_name=$1
    local url=$2
    local expected_status=$3

    echo -n "Testing $service_name... "

    if curl -s -f "$url" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

test_database() {
    echo -n "Testing database connection... "

    if docker exec listlift-ai-postgres-1 psql -U listlift -d listlift_ai -c "SELECT 1;" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

test_redis() {
    echo -n "Testing Redis connection... "

    if docker exec listlift-ai-redis-1 redis-cli ping > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

# Run tests
echo ""
echo "🔍 Running tests..."
echo ""

# Test database
test_database
db_result=$?

# Test Redis
test_redis
redis_result=$?

# Test upload service
test_service "Upload Service" "http://localhost:3001/health"
upload_result=$?

# Test database tables
echo -n "Testing database tables... "
if docker exec listlift-ai-postgres-1 psql -U listlift -d listlift_ai -c "\dt" | grep -q "products\|listings"; then
    echo -e "${GREEN}✓ PASS${NC}"
    tables_result=0
else
    echo -e "${RED}✗ FAIL${NC}"
    tables_result=1
fi

# Summary
echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║                    Test Results                  ║"
echo "╚═══════════════════════════════════════════════════╝"

total_tests=4
passed_tests=0

if [ $db_result -eq 0 ]; then
    echo -e "Database: ${GREEN}✓ PASS${NC}"
    ((passed_tests++))
else
    echo -e "Database: ${RED}✗ FAIL${NC}"
fi

if [ $redis_result -eq 0 ]; then
    echo -e "Redis: ${GREEN}✓ PASS${NC}"
    ((passed_tests++))
else
    echo -e "Redis: ${RED}✗ FAIL${NC}"
fi

if [ $upload_result -eq 0 ]; then
    echo -e "Upload Service: ${GREEN}✓ PASS${NC}"
    ((passed_tests++))
else
    echo -e "Upload Service: ${RED}✗ FAIL${NC}"
fi

if [ $tables_result -eq 0 ]; then
    echo -e "Database Tables: ${GREEN}✓ PASS${NC}"
    ((passed_tests++))
else
    echo -e "Database Tables: ${RED}✗ FAIL${NC}"
fi

echo ""
echo "Results: $passed_tests/$total_tests tests passed"

if [ $passed_tests -eq $total_tests ]; then
    echo -e "${GREEN}🎉 All tests passed! Local setup is working correctly.${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Test image upload: curl -X POST http://localhost:3001/upload -F 'image=@/path/to/image.jpg'"
    echo "2. Start additional services: docker-compose up -d vision-service llm-service"
    echo "3. Deploy agents: ./start-agents.sh"
    exit 0
else
    echo -e "${RED}❌ Some tests failed. Check the logs above.${NC}"
    echo ""
    echo "Troubleshooting:"
    echo "1. Check service logs: docker-compose logs [service-name]"
    echo "2. Restart services: docker-compose restart"
    echo "3. Check environment: cat .env"
    exit 1
fi
