#!/bin/bash
# Unit test for aider integration
# Tests the actual aider command with a minimal prompt

set -e

PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"
cd "$PROJECT_DIR"

source .env

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "========================================"
echo "Testing aider Integration"
echo "========================================"
echo ""

# Check prerequisites
if [ -z "${LISTLIFT_BLUEPRINT_ID:-}" ]; then
    echo -e "${RED}✗ ERROR${NC}: No blueprint configured"
    echo "Run: ./create-blueprint-v2.sh"
    exit 1
fi

if [ -z "${GROQ_API_KEY:-}" ] && [ -z "${OPENAI_API_KEY:-}" ]; then
    echo -e "${RED}✗ ERROR${NC}: No LLM API key configured"
    echo "Add GROQ_API_KEY or OPENAI_API_KEY to .env"
    exit 1
fi

# Create test devbox
echo "Creating test devbox with blueprint..."
response=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{
        \"name\": \"test-gpt-engineer-$(date +%s)\",
        \"blueprint_id\": \"${LISTLIFT_BLUEPRINT_ID}\",
        \"launch_parameters\": {
            \"resource_size_request\": \"SMALL\",
            \"keep_alive_time_seconds\": 300
        }
    }")

devbox_id=$(echo "$response" | jq -r '.id')

if [ -z "$devbox_id" ] || [ "$devbox_id" = "null" ]; then
    echo -e "${RED}✗ FAIL${NC}: Could not create devbox"
    echo "Response: $response"
    exit 1
fi

echo -e "${GREEN}✓${NC} Created devbox: $devbox_id"

# Wait for provisioning
echo "Waiting for devbox to be ready..."
for i in {1..30}; do
    sleep 2
    status=$(curl -s "https://api.runloop.ai/v1/devboxes/${devbox_id}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')
    
    if [ "$status" = "running" ]; then
        echo -e "${GREEN}✓${NC} Devbox is running"
        break
    fi
    
    echo "  Status: $status ($i/30)"
done

if [ "$status" != "running" ]; then
    echo -e "${RED}✗ FAIL${NC}: Devbox failed to start"
    exit 1
fi

# Test 1: Verify aider exists
echo ""
echo "Test 1: Checking aider installation..."
result=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "which aider", "shell_name": "test"}')

aider_path=$(echo "$result" | jq -r '.stdout')
if echo "$aider_path" | grep -q "aider"; then
    echo -e "${GREEN}✓ PASS${NC}: aider found at: $aider_path"
else
    echo -e "${RED}✗ FAIL${NC}: aider not found"
    exit 1
fi

# Test 2: Check aider version/help
echo ""
echo "Test 2: Checking aider works..."
result=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "aider --help 2>&1 | head -5", "shell_name": "test"}')

help_output=$(echo "$result" | jq -r '.stdout')
if echo "$help_output" | grep -q "usage:\|Usage:"; then
    echo -e "${GREEN}✓ PASS${NC}: aider command works"
else
    echo -e "${RED}✗ FAIL${NC}: aider --help failed"
    echo "Output: $help_output"
    exit 1
fi

# Test 3: Create minimal test prompt
echo ""
echo "Test 3: Testing aider with minimal prompt..."

test_prompt="Create a simple hello.py file that prints 'Hello World'"
test_prompt_b64=$(echo "$test_prompt" | base64)

# Write prompt file
echo "  Writing prompt file..."
curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"mkdir -p /tmp/aider-test && echo '$test_prompt_b64' | base64 -d > /tmp/aider-test/.aider_message.txt\", \"shell_name\": \"test\"}" > /dev/null

# Configure API key
if [ -n "${GROQ_API_KEY:-}" ]; then
    echo "  Using Groq API with Qwen Coder..."
    api_config="export GROQ_API_KEY='${GROQ_API_KEY}' && "
    model_flag="--model groq/qwen2.5-coder-32b-instruct"
else
    echo "  Using OpenAI API..."
    api_config="export OPENAI_API_KEY='${OPENAI_API_KEY}' && "
    model_flag="--model gpt-4o-mini"
fi

# Run aider
echo "  Running aider (this will take 1-3 minutes)..."
echo "  Command: cd /tmp/aider-test && ${api_config}aider ${model_flag} --yes --message-file .aider_message.txt"

start_time=$(date +%s)
result=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"cd /tmp/aider-test && ${api_config}aider ${model_flag} --yes --message-file .aider_message.txt 2>&1\", \"shell_name\": \"test\"}")
end_time=$(date +%s)
duration=$((end_time - start_time))

stdout=$(echo "$result" | jq -r '.stdout')
stderr=$(echo "$result" | jq -r '.stderr')
exit_code=$(echo "$result" | jq -r '.exit_status')

echo "  Completed in ${duration}s (exit code: $exit_code)"

if [ "$exit_code" = "0" ]; then
    echo -e "${GREEN}✓ PASS${NC}: aider completed successfully"
else
    echo -e "${RED}✗ FAIL${NC}: aider failed with exit code $exit_code"
    echo "STDOUT:"
    echo "$stdout"
    echo "STDERR:"
    echo "$stderr"
fi

# Check if files were created
echo ""
echo "Test 4: Checking if files were created..."
files_result=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "ls -la /tmp/aider-test/", "shell_name": "test"}')

files=$(echo "$files_result" | jq -r '.stdout')
echo "Files created:"
echo "$files"

if echo "$files" | grep -q "\.py"; then
    echo -e "${GREEN}✓ PASS${NC}: Python files were created"
    
    # Show what was created
    echo ""
    echo "Generated hello.py:"
    hello_result=$(curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{"command": "cat /tmp/aider-test/hello.py 2>/dev/null || find /tmp/aider-test -name \"*.py\" -exec cat {} \\;", "shell_name": "test"}')
    
    echo "$hello_result" | jq -r '.stdout'
else
    echo -e "${YELLOW}⚠ WARN${NC}: No Python files found, but aider may have created other files"
fi

# Cleanup
echo ""
echo "Cleaning up..."
curl -s -X POST "https://api.runloop.ai/v1/devboxes/${devbox_id}/shutdown" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null

echo -e "${GREEN}✓${NC}: Test devbox shut down"

echo ""
echo "========================================"
echo "aider Integration Test Complete"
echo "========================================"

if [ "$exit_code" = "0" ]; then
    echo -e "${GREEN}✓ aider is working correctly${NC}"
    echo ""
    echo "The system is ready to run agents."
    exit 0
else
    echo -e "${RED}✗ aider failed - fix issues before running agents${NC}"
    exit 1
fi
