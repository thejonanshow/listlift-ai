#!/bin/bash
# Test suite for start-agents.sh
# Tests individual functions before running full orchestration

set -e

PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"
cd "$PROJECT_DIR"

# Load environment only - don't source the script
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

TESTS_PASSED=0
TESTS_FAILED=0

# Test helper
assert_equals() {
    local expected=$1
    local actual=$2
    local test_name=$3
    
    if [ "$expected" = "$actual" ]; then
        echo -e "${GREEN}✓ PASS${NC}: $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}: $test_name"
        echo "  Expected: $expected"
        echo "  Got: $actual"
        ((TESTS_FAILED++))
        return 1
    fi
}

assert_contains() {
    local haystack=$1
    local needle=$2
    local test_name=$3
    
    if echo "$haystack" | grep -q "$needle"; then
        echo -e "${GREEN}✓ PASS${NC}: $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}: $test_name"
        echo "  Expected to contain: $needle"
        echo "  In: ${haystack:0:100}..."
        ((TESTS_FAILED++))
        return 1
    fi
}

assert_file_exists() {
    local filepath=$1
    local test_name=$2
    
    if [ -f "$filepath" ]; then
        echo -e "${GREEN}✓ PASS${NC}: $test_name"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}: $test_name"
        echo "  File not found: $filepath"
        ((TESTS_FAILED++))
        return 1
    fi
}

echo "========================================"
echo "Testing ListLift AI Agent System"
echo "========================================"
echo ""

# Test 1: Environment variables loaded
echo "Testing environment setup..."
assert_file_exists ".env" "Environment file exists"
if [ -n "$RUNLOOP_API_KEY" ]; then
    echo -e "${GREEN}✓ PASS${NC}: RUNLOOP_API_KEY loaded"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAIL${NC}: RUNLOOP_API_KEY not loaded"
    ((TESTS_FAILED++))
fi

# Test 2: Blueprint exists
echo ""
echo "Testing blueprint..."
if [ -n "${LISTLIFT_BLUEPRINT_ID:-}" ]; then
    echo -e "${GREEN}✓ PASS${NC}: Blueprint ID configured: $LISTLIFT_BLUEPRINT_ID"
    ((TESTS_PASSED++))
    
    # Check blueprint status
    blueprint_status=$(curl -s -X GET "https://api.runloop.ai/v1/blueprints/${LISTLIFT_BLUEPRINT_ID}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')
    
    if [ "$blueprint_status" = "build_complete" ]; then
        echo -e "${GREEN}✓ PASS${NC}: Blueprint is ready"
        ((TESTS_PASSED++))
    else
        echo -e "${YELLOW}⚠ WARN${NC}: Blueprint status: $blueprint_status"
    fi
else
    echo -e "${YELLOW}⚠ WARN${NC}: No blueprint configured - will be slower"
fi

# Test 3: LLM API key configured
echo ""
echo "Testing LLM API configuration..."
if [ -n "${GROQ_API_KEY:-}" ]; then
    echo -e "${GREEN}✓ PASS${NC}: Groq API key configured"
    ((TESTS_PASSED++))
elif [ -n "${TOGETHER_AI_API_KEY:-}" ]; then
    echo -e "${GREEN}✓ PASS${NC}: Together.AI API key configured"
    ((TESTS_PASSED++))
elif [ -n "${OPENAI_API_KEY:-}" ]; then
    echo -e "${GREEN}✓ PASS${NC}: OpenAI API key configured"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAIL${NC}: No LLM API key configured"
    echo "  Add GROQ_API_KEY, TOGETHER_AI_API_KEY, or OPENAI_API_KEY to .env"
    ((TESTS_FAILED++))
fi

# Test 4: Test devbox creation
echo ""
echo "Testing Runloop API..."
test_devbox_response=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "test-listlift-validation",
        "blueprint_id": "'"${LISTLIFT_BLUEPRINT_ID}"'",
        "launch_parameters": {
            "resource_size_request": "SMALL",
            "keep_alive_time_seconds": 60
        }
    }')

test_devbox_id=$(echo "$test_devbox_response" | jq -r '.id')

if [ -n "$test_devbox_id" ] && [ "$test_devbox_id" != "null" ]; then
    echo -e "${GREEN}✓ PASS${NC}: Can create devbox: $test_devbox_id"
    ((TESTS_PASSED++))
    
    # Wait for it to start
    echo "  Waiting for devbox to provision..."
    sleep 10
    
    # Test command execution
    test_exec=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${test_devbox_id}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{"command": "echo test123", "shell_name": "test"}')
    
    test_output=$(echo "$test_exec" | jq -r '.stdout')
    assert_contains "$test_output" "test123" "Can execute commands on devbox"
    
    # Test aider is available
    aider_check=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${test_devbox_id}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{"command": "which aider", "shell_name": "test"}')
    
    aider_path=$(echo "$aider_check" | jq -r '.stdout')
    assert_contains "$aider_path" "aider" "aider is installed in blueprint"
    
    # Test file write via base64
    echo "  Testing file write mechanism..."
    test_content="Hello World Test"
    test_content_b64=$(echo "$test_content" | base64)
    
    write_test=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${test_devbox_id}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d "{\"command\": \"echo '$test_content_b64' | base64 -d > /tmp/test.txt && cat /tmp/test.txt\", \"shell_name\": \"test\"}")
    
    write_output=$(echo "$write_test" | jq -r '.stdout')
    assert_contains "$write_output" "$test_content" "Base64 file write works"
    
    # Cleanup
    echo "  Shutting down test devbox..."
    curl -s -X POST "https://api.runloop.ai/v1/devboxes/${test_devbox_id}/shutdown" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
    
    echo -e "${GREEN}✓ PASS${NC}: Test devbox cleaned up"
    ((TESTS_PASSED++))
else
    echo -e "${RED}✗ FAIL${NC}: Cannot create devbox"
    echo "  Response: $test_devbox_response"
    ((TESTS_FAILED++))
fi

# Test 5: Prompts file exists and is valid
echo ""
echo "Testing prompts..."
assert_file_exists "RUNLOOP_PROMPTS.md" "Prompts file exists"

if [ -f "RUNLOOP_PROMPTS.md" ]; then
    prompt_1=$(awk '/^## Agent 1: /{flag=1; next} /^## (Agent [0-9]:|Docker Compose)/{flag=0} flag' RUNLOOP_PROMPTS.md)
    if [ -n "$prompt_1" ] && [ ${#prompt_1} -gt 100 ]; then
        echo -e "${GREEN}✓ PASS${NC}: Agent 1 prompt extracted (${#prompt_1} chars)"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗ FAIL${NC}: Agent 1 prompt too short or missing"
        ((TESTS_FAILED++))
    fi
fi

# Test 6: Required scripts exist
echo ""
echo "Testing required scripts..."
assert_file_exists "start-agents.sh" "Main orchestrator exists"
assert_file_exists "monitor-server.js" "Monitor server exists"
assert_file_exists "create-blueprint-v2.sh" "Blueprint creator exists"

# Summary
echo ""
echo "========================================"
echo "Test Results"
echo "========================================"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed! System is ready.${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Run: ./start-agents.sh"
    echo "  2. Monitor: http://localhost:3999"
    exit 0
else
    echo -e "${RED}✗ Some tests failed. Fix issues before running.${NC}"
    exit 1
fi
