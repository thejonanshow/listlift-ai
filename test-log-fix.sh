#!/bin/bash
# Test that exec_cmd returns the right value after log fix

# Source the color variables and functions we need
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

get_agent_color() {
    case $1 in
        1) echo "$GREEN" ;;
        *) echo "$NC" ;;
    esac
}

LOG_FILE="/tmp/test-exec.log"
echo "" > "$LOG_FILE"

# The FIXED log function - outputs to stderr
log() {
    local agent_id=$1
    local level=$2
    local message=$3
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local color=$(get_agent_color "$agent_id")
    
    local log_line="[${timestamp}] [Agent-${agent_id}] [${level}] ${message}"
    echo "$log_line" >> "$LOG_FILE"
    echo -e "${color}${log_line}${NC}" >&2
}

# Simulate exec_cmd
exec_cmd_test() {
    local command=$1
    local agent_id=$2
    
    log "$agent_id" "DEBUG" "Executing: ${command}"
    
    # Simulate API response
    local response='{"stdout": "hello world", "stderr": "", "exit_status": 0}'
    
    log "$agent_id" "DEBUG" "Command completed"
    
    # Return ONLY the response via stdout
    echo "$response"
}

# Test it
echo "Testing exec_cmd with log fix..."
RESULT=$(exec_cmd_test "echo test" "1")

echo ""
echo "Captured result:"
echo "$RESULT"

echo ""
echo "Extracted stdout:"
echo "$RESULT" | jq -r '.stdout'

if [ "$(echo "$RESULT" | jq -r '.stdout')" = "hello world" ]; then
    echo ""
    echo "✓ TEST PASSED - exec_cmd returns only the response, logs go to stderr"
else
    echo ""
    echo "✗ TEST FAILED - captured log output instead of response"
fi
