#!/bin/bash
set -e

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"
PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"
OUTPUT_DIR="${PROJECT_DIR}/agent-1-output"

# Load env
if [ -f "${PROJECT_DIR}/.env" ]; then
    source "${PROJECT_DIR}/.env"
fi

if [ -z "$GROQ_API_KEY" ]; then
    echo "ERROR: GROQ_API_KEY not found in .env"
    exit 1
fi

# Default to suspend during development, can be overridden in .env
KEEP_SUSPENDED=${KEEP_SUSPENDED:-true}

echo "╔═══════════════════════════════════════════════════╗"
echo "║   ListLift AI - Agent 1 Deployment                ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""
echo "Strategy: $([ "$KEEP_SUSPENDED" = "true" ] && echo "SUSPEND (fast resume, ~\$0.02/hr)" || echo "SHUTDOWN (no cost, 30s startup)")"
echo ""

# Create devbox from blueprint
RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "listlift-agent-1",
        "blueprint_id": "'"${LISTLIFT_BLUEPRINT_ID}"'",
        "launch_parameters": {
            "resource_size_request": "LARGE",
            "keep_alive_time_seconds": 3600
        }
    }')

DEVBOX_ID=$(echo "$RESPONSE" | jq -r '.id')
echo "Devbox: $DEVBOX_ID"

# Save devbox ID for management
echo "$DEVBOX_ID" > "${PROJECT_DIR}/.agent-1-devbox-id"

# Wait for ready
for i in {1..60}; do
    sleep 3
    STATUS=$(curl -s "${API_BASE}/devboxes/${DEVBOX_ID}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')
    echo "Status: $STATUS"
    [ "$STATUS" = "running" ] && break
done

# Fix workspace permissions
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "sudo chown -R user:user /workspace"}' > /dev/null

# Get prompt
PROMPT=$(awk '/^## Agent 1: /{flag=1; next} /^## Agent [0-9]:/{flag=0} flag' "${PROJECT_DIR}/RUNLOOP_PROMPTS.md")

# Call Groq
FULL_PROMPT="You are building a microservice for ListLift AI.

${PROMPT}

CRITICAL: Use filepath as code fence language like this:
\`\`\`services/database/schema.sql
code here
\`\`\`
NOT like this: \`\`\`sql

Create all files and provide a summary."

# Write prompt to file
PROMPT_B64=$(printf '%s' "$FULL_PROMPT" | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$PROMPT_B64' | base64 -d > /workspace/prompt.txt\"}" > /dev/null

# Create API calling script with embedded key
echo "Creating API script..."
cat > /tmp/call_groq.sh << EOF
#!/bin/bash
PROMPT=\$(cat /workspace/prompt.txt)
curl -s "https://api.groq.com/openai/v1/chat/completions" \\
  -H "Content-Type: application/json" \\
  -H "Authorization: Bearer ${GROQ_API_KEY}" \\
  -d "{\\"model\\":\\"llama-3.3-70b-versatile\\",\\"messages\\":[{\\"role\\":\\"user\\",\\"content\\":\$(echo "\$PROMPT" | jq -Rs .)}],\\"temperature\\":0.1,\\"max_tokens\\":8000}"
EOF

SCRIPT_B64=$(cat /tmp/call_groq.sh | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$SCRIPT_B64' | base64 -d > /workspace/call_api.sh && chmod +x /workspace/call_api.sh\"}" > /dev/null

echo "Calling Groq API..."
API_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "bash /workspace/call_api.sh"}')

# Check if API call succeeded
EXIT_STATUS=$(echo "$API_RESPONSE" | jq -r '.exit_status')
if [ "$EXIT_STATUS" != "0" ]; then
    echo "ERROR: API call failed with exit status $EXIT_STATUS"
    echo "STDERR:"
    echo "$API_RESPONSE" | jq -r '.stderr'
    echo "STDOUT:"
    echo "$API_RESPONSE" | jq -r '.stdout'
    exit 1
fi

# Extract the LLM response from the JSON
RAW_OUTPUT=$(echo "$API_RESPONSE" | jq -r '.stdout')
LLM_OUTPUT=$(echo "$RAW_OUTPUT" | jq -r '.choices[0].message.content // empty')

if [ -z "$LLM_OUTPUT" ]; then
    echo "ERROR: No LLM response"
    echo "Raw API output:"
    echo "$RAW_OUTPUT"
    exit 1
fi

echo "Got response: ${#LLM_OUTPUT} chars"

# Save output
OUTPUT_B64=$(printf '%s' "$LLM_OUTPUT" | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$OUTPUT_B64' | base64 -d > /workspace/output.md\"}" > /dev/null

# Copy parser
PARSER_B64=$(cat "${PROJECT_DIR}/parser_fixed.py" | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$PARSER_B64' | base64 -d > /workspace/parse.py\"}" > /dev/null

# Parse and create files
echo "Parsing output..."
PARSE_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "cd /workspace && mv output.md LLM_RAW_OUTPUT.md && python3 parse.py"}')

echo "$PARSE_RESPONSE" | jq -r '.stdout'
PARSE_STDERR=$(echo "$PARSE_RESPONSE" | jq -r '.stderr')
if [ -n "$PARSE_STDERR" ]; then
    echo "Parser errors:" >&2
    echo "$PARSE_STDERR" >&2
fi

# List files
echo ""
echo "Files created in devbox:"
FILES_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "find /workspace -type f -not -path \"*/.*\" -not -name \"*.sh\" -not -name \"*.txt\" -not -name \"parse.py\" | head -30"}')

echo "$FILES_RESPONSE" | jq -r '.stdout'

# Download files from devbox
echo ""
echo "Downloading files from devbox..."
mkdir -p "$OUTPUT_DIR"

# Create archive in devbox
echo "Creating archive..."
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "cd /workspace && tar czf /tmp/agent1-output.tar.gz services packages LLM_RAW_OUTPUT.md 2>/dev/null || true"}' > /dev/null

# Download the archive
echo "Downloading archive..."
ARCHIVE_B64=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "base64 /tmp/agent1-output.tar.gz"}' | jq -r '.stdout')

if [ -n "$ARCHIVE_B64" ] && [ "$ARCHIVE_B64" != "null" ]; then
    echo "$ARCHIVE_B64" | base64 -d > "${OUTPUT_DIR}/agent1-output.tar.gz"
    cd "$OUTPUT_DIR"
    tar xzf agent1-output.tar.gz
    rm agent1-output.tar.gz
    echo "Files extracted to: $OUTPUT_DIR"
else
    echo "Warning: Could not download archive"
fi

# Suspend or shutdown based on strategy
echo ""
if [ "$KEEP_SUSPENDED" = "true" ]; then
    echo "Suspending devbox (fast resume, ongoing cost ~\$0.02/hr)..."
    SUSPEND_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/suspend" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}")
    echo "✓ Devbox suspended"
    echo ""
    echo "💡 To resume: ./start-agents.sh (will auto-resume if found)"
    echo "💡 To shutdown and stop costs: ./manage-devboxes.sh"
else
    echo "Shutting down devbox (no ongoing cost)..."
    curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/shutdown" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
    echo "✓ Devbox shut down"
    rm -f "${PROJECT_DIR}/.agent-1-devbox-id"
fi

echo ""
echo "═══════════════════════════════════════════════════"
echo "✓ Agent 1 complete!"
echo "═══════════════════════════════════════════════════"
