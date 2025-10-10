#!/bin/bash
set -e

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"
PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"

# Load env
if [ -f "${PROJECT_DIR}/.env" ]; then
    source "${PROJECT_DIR}/.env"
fi

if [ -z "$GROQ_API_KEY" ]; then
    echo "ERROR: GROQ_API_KEY not found in .env"
    exit 1
fi

KEEP_SUSPENDED=${KEEP_SUSPENDED:-true}

echo "╔═══════════════════════════════════════════════════╗"
echo "║   Testing Agent 2 with Fixed Prompt               ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""

AGENT_NUM=2
OUTPUT_DIR="${PROJECT_DIR}/agent-${AGENT_NUM}-output-test"

# Create devbox
echo "Creating devbox..."
RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{
        "name": "listlift-agent-2-test",
        "blueprint_id": "'"${LISTLIFT_BLUEPRINT_ID}"'",
        "launch_parameters": {
            "resource_size_request": "LARGE",
            "keep_alive_time_seconds": 3600
        }
    }')

DEVBOX_ID=$(echo "$RESPONSE" | jq -r '.id')
echo "Devbox: $DEVBOX_ID"

# Wait for ready
echo -n "Waiting for devbox..."
for i in {1..60}; do
    sleep 3
    STATUS=$(curl -s "${API_BASE}/devboxes/${DEVBOX_ID}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')
    if [ "$STATUS" = "running" ]; then
        echo " ✓"
        break
    fi
    echo -n "."
done

# Fix permissions
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "sudo chown -R user:user /workspace"}' > /dev/null

# Get prompt for Agent 2
PROMPT=$(awk "/^## Agent ${AGENT_NUM}:/{flag=1; next} /^## Agent [0-9]:/{flag=0} flag" "${PROJECT_DIR}/RUNLOOP_PROMPTS.md")

# Build MUCH more explicit prompt
FULL_PROMPT="You are building a microservice for ListLift AI.

${PROMPT}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🚨 CRITICAL FILE FORMAT REQUIREMENTS 🚨
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

YOU MUST USE THE FILEPATH AS THE CODE FENCE IDENTIFIER.

✅ CORRECT FORMAT - Use the FULL FILEPATH after the backticks:
\`\`\`services/upload/src/index.ts
import express from 'express';
// ... code here
\`\`\`

\`\`\`services/upload/package.json
{
  \"name\": \"upload-service\"
}
\`\`\`

❌ WRONG FORMAT - DO NOT use language names like typescript, json, etc:
\`\`\`typescript    ← WRONG! Will be skipped!
\`\`\`json         ← WRONG! Will be skipped!
\`\`\`javascript   ← WRONG! Will be skipped!

EVERY code block MUST start with a filepath containing at least one forward slash (/).

Examples of REQUIRED formats:
- \`\`\`services/upload/src/index.ts
- \`\`\`services/upload/package.json
- \`\`\`services/upload/Dockerfile
- \`\`\`services/upload/README.md

If you use \`\`\`typescript or \`\`\`json, the file will NOT be created!

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Now create ALL required files with the correct format."

# Write prompt
PROMPT_B64=$(printf '%s' "$FULL_PROMPT" | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$PROMPT_B64' | base64 -d > /workspace/prompt.txt\"}" > /dev/null

# Create API script
cat > /tmp/call_groq_test.sh << EOF
#!/bin/bash
PROMPT=\$(cat /workspace/prompt.txt)
curl -s "https://api.groq.com/openai/v1/chat/completions" \\
  -H "Content-Type: application/json" \\
  -H "Authorization: Bearer ${GROQ_API_KEY}" \\
  -d "{\\"model\\":\\"llama-3.3-70b-versatile\\",\\"messages\\":[{\\"role\\":\\"user\\",\\"content\\":\$(echo "\$PROMPT" | jq -Rs .)}],\\"temperature\\":0.1,\\"max_tokens\\":8000}"
EOF

SCRIPT_B64=$(cat /tmp/call_groq_test.sh | base64)
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{\"command\": \"printf '%s' '$SCRIPT_B64' | base64 -d > /workspace/call_api.sh && chmod +x /workspace/call_api.sh\"}" > /dev/null

# Call LLM
echo "Calling Groq API..."
API_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "bash /workspace/call_api.sh"}')

EXIT_STATUS=$(echo "$API_RESPONSE" | jq -r '.exit_status')
if [ "$EXIT_STATUS" != "0" ]; then
    echo "❌ ERROR: API call failed"
    echo "$API_RESPONSE" | jq .
    exit 1
fi

RAW_OUTPUT=$(echo "$API_RESPONSE" | jq -r '.stdout')
LLM_OUTPUT=$(echo "$RAW_OUTPUT" | jq -r '.choices[0].message.content // empty')

if [ -z "$LLM_OUTPUT" ]; then
    echo "❌ ERROR: No LLM response"
    exit 1
fi

echo "Got response: ${#LLM_OUTPUT} chars"

# Save and parse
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

# Parse
echo "Parsing output..."
PARSE_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "cd /workspace && mv output.md LLM_RAW_OUTPUT.md && python3 parse.py"}')

echo "$PARSE_RESPONSE" | jq -r '.stdout'
echo "$PARSE_RESPONSE" | jq -r '.stderr' >&2

# List created files
echo ""
echo "Files created in devbox:"
FILES_RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "find /workspace -type f -not -path \"*/.*\" -not -name \"*.sh\" -not -name \"*.txt\" -not -name \"parse.py\" | sort"}')

echo "$FILES_RESPONSE" | jq -r '.stdout'

# Download files
echo ""
echo "Downloading files..."
mkdir -p "$OUTPUT_DIR"

curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "cd /workspace && tar czf /tmp/output.tar.gz services 2>/dev/null || echo \"No services dir\""}' > /dev/null

ARCHIVE_B64=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "base64 /tmp/output.tar.gz 2>/dev/null || echo \"\""}' | jq -r '.stdout')

if [ -n "$ARCHIVE_B64" ] && [ "$ARCHIVE_B64" != "null" ] && [ "$ARCHIVE_B64" != "" ]; then
    echo "$ARCHIVE_B64" | base64 -d > "${OUTPUT_DIR}/output.tar.gz"
    cd "$OUTPUT_DIR"
    tar xzf output.tar.gz 2>/dev/null || true
    rm output.tar.gz
    echo "✓ Files extracted to: $OUTPUT_DIR"
    echo ""
    echo "Local directory structure:"
    ls -R "$OUTPUT_DIR"
else
    echo "⚠️ No files to download"
fi

# Shutdown test devbox
curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/shutdown" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null

echo ""
echo "✅ Test complete!"
