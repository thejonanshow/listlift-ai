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
echo "║   ListLift AI - Complete Agent Deployment         ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""
echo "📋 Execution Plan:"
echo "  Phase 1: Agent 1 (Database) - MUST COMPLETE FIRST ⏸️"
echo "  Phase 2: Agents 2, 3, 4, 6 - RUN IN PARALLEL 🚀"
echo "  Phase 3: Agent 5 (Orchestrator) - After 3, 4 ⏸️"
echo "  Phase 4: Agent 7 (PWA) - After all backend ⏸️"
echo ""
echo "Strategy: $([ "$KEEP_SUSPENDED" = "true" ] && echo "SUSPEND (fast resume)" || echo "SHUTDOWN (no cost)")"
echo ""

# Function to deploy an agent
deploy_agent() {
    local AGENT_NUM=$1
    local AGENT_NAME=$2
    local OUTPUT_DIR="${PROJECT_DIR}/agent-${AGENT_NUM}-output"
    
    echo ""
    echo "════════════════════════════════════════════════════"
    echo "🚀 Starting Agent ${AGENT_NUM}: ${AGENT_NAME}"
    echo "════════════════════════════════════════════════════"
    
    # Create devbox
    RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{
            "name": "listlift-agent-'"${AGENT_NUM}"'",
            "blueprint_id": "'"${LISTLIFT_BLUEPRINT_ID}"'",
            "launch_parameters": {
                "resource_size_request": "LARGE",
                "keep_alive_time_seconds": 3600
            }
        }')
    
    DEVBOX_ID=$(echo "$RESPONSE" | jq -r '.id')
    echo "Devbox: $DEVBOX_ID"
    echo "$DEVBOX_ID" > "${PROJECT_DIR}/.agent-${AGENT_NUM}-devbox-id"
    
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
    
    # Get prompt for this agent
    PROMPT=$(awk "/^## Agent ${AGENT_NUM}:/{flag=1; next} /^## Agent [0-9]:/{flag=0} flag" "${PROJECT_DIR}/RUNLOOP_PROMPTS.md")
    
    # Build full prompt
    FULL_PROMPT="You are building a microservice for ListLift AI.

${PROMPT}

CRITICAL: Use filepath as code fence language like this:
\`\`\`services/database/schema.sql
code here
\`\`\`
NOT like this: \`\`\`sql

Create all files and provide a summary."
    
    # Write prompt
    PROMPT_B64=$(printf '%s' "$FULL_PROMPT" | base64)
    curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d "{\"command\": \"printf '%s' '$PROMPT_B64' | base64 -d > /workspace/prompt.txt\"}" > /dev/null
    
    # Create API script
    cat > /tmp/call_groq_${AGENT_NUM}.sh << EOF
#!/bin/bash
PROMPT=\$(cat /workspace/prompt.txt)
curl -s "https://api.groq.com/openai/v1/chat/completions" \\
  -H "Content-Type: application/json" \\
  -H "Authorization: Bearer ${GROQ_API_KEY}" \\
  -d "{\\"model\\":\\"llama-3.3-70b-versatile\\",\\"messages\\":[{\\"role\\":\\"user\\",\\"content\\":\$(echo "\$PROMPT" | jq -Rs .)}],\\"temperature\\":0.1,\\"max_tokens\\":8000}"
EOF
    
    SCRIPT_B64=$(cat /tmp/call_groq_${AGENT_NUM}.sh | base64)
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
        return 1
    fi
    
    RAW_OUTPUT=$(echo "$API_RESPONSE" | jq -r '.stdout')
    LLM_OUTPUT=$(echo "$RAW_OUTPUT" | jq -r '.choices[0].message.content // empty')
    
    if [ -z "$LLM_OUTPUT" ]; then
        echo "❌ ERROR: No LLM response"
        return 1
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
    
    # Download files
    echo "Downloading files..."
    mkdir -p "$OUTPUT_DIR"
    
    curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{"command": "cd /workspace && tar czf /tmp/output.tar.gz services packages LLM_RAW_OUTPUT.md 2>/dev/null || tar czf /tmp/output.tar.gz * 2>/dev/null"}' > /dev/null
    
    ARCHIVE_B64=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d '{"command": "base64 /tmp/output.tar.gz"}' | jq -r '.stdout')
    
    if [ -n "$ARCHIVE_B64" ] && [ "$ARCHIVE_B64" != "null" ]; then
        echo "$ARCHIVE_B64" | base64 -d > "${OUTPUT_DIR}/output.tar.gz"
        cd "$OUTPUT_DIR"
        tar xzf output.tar.gz 2>/dev/null || true
        rm output.tar.gz
        echo "✓ Files extracted to: $OUTPUT_DIR"
    fi
    
    # Suspend or shutdown
    if [ "$KEEP_SUSPENDED" = "true" ]; then
        curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/suspend" \
            -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
        echo "✓ Devbox suspended"
    else
        curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/shutdown" \
            -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
        echo "✓ Devbox shut down"
        rm -f "${PROJECT_DIR}/.agent-${AGENT_NUM}-devbox-id"
    fi
    
    echo "✅ Agent ${AGENT_NUM} complete!"
    return 0
}

# PHASE 1: Agent 1 MUST complete first
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PHASE 1: Database & Shared Types (BLOCKING)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

deploy_agent 1 "Database & Shared Types"

if [ $? -ne 0 ]; then
    echo "❌ Agent 1 failed - cannot proceed"
    exit 1
fi

echo ""
echo "✅ Phase 1 complete - Types package ready"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PHASE 2: Starting Agents 2, 3, 4, 6 in PARALLEL"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Start agents 2, 3, 4, 6 in parallel
deploy_agent 2 "Upload Service" &
PID_2=$!

deploy_agent 3 "Vision Service" &
PID_3=$!

deploy_agent 4 "LLM Service" &
PID_4=$!

deploy_agent 6 "Listing Service" &
PID_6=$!

# Wait for all to complete
echo ""
echo "⏳ Waiting for agents 2, 3, 4, 6 to complete..."
echo ""

wait $PID_2
RESULT_2=$?

wait $PID_3
RESULT_3=$?

wait $PID_4
RESULT_4=$?

wait $PID_6
RESULT_6=$?

if [ $RESULT_2 -ne 0 ] || [ $RESULT_3 -ne 0 ] || [ $RESULT_4 -ne 0 ] || [ $RESULT_6 -ne 0 ]; then
    echo "❌ One or more agents in Phase 2 failed"
    echo "   Agent 2: $([ $RESULT_2 -eq 0 ] && echo "✓" || echo "✗")"
    echo "   Agent 3: $([ $RESULT_3 -eq 0 ] && echo "✓" || echo "✗")"
    echo "   Agent 4: $([ $RESULT_4 -eq 0 ] && echo "✓" || echo "✗")"
    echo "   Agent 6: $([ $RESULT_6 -eq 0 ] && echo "✓" || echo "✗")"
    exit 1
fi

echo ""
echo "✅ Phase 2 complete - All independent services ready"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PHASE 3: Orchestrator (depends on 3, 4)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

deploy_agent 5 "Orchestrator Service"

if [ $? -ne 0 ]; then
    echo "❌ Agent 5 failed"
    exit 1
fi

echo ""
echo "✅ Phase 3 complete - Orchestrator ready"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📍 PHASE 4: PWA (depends on all backend)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

deploy_agent 7 "PWA Application"

if [ $? -ne 0 ]; then
    echo "❌ Agent 7 failed"
    exit 1
fi

echo ""
echo "╔═══════════════════════════════════════════════════╗"
echo "║  🎉 ALL AGENTS COMPLETE! 🎉                       ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""
echo "Generated outputs:"
echo "  • agent-1-output/ - Database & Types"
echo "  • agent-2-output/ - Upload Service"
echo "  • agent-3-output/ - Vision Service"
echo "  • agent-4-output/ - LLM Service"
echo "  • agent-5-output/ - Orchestrator"
echo "  • agent-6-output/ - Listing Service"
echo "  • agent-7-output/ - PWA Application"
echo ""
echo "Next steps:"
echo "  1. Review generated code in each output directory"
echo "  2. Test each service independently"
echo "  3. Deploy with docker-compose"
echo ""

if [ "$KEEP_SUSPENDED" = "true" ]; then
    echo "💡 Devboxes are suspended (~\$0.14/hr total)"
    echo "   Run: ./manage-devboxes.sh to shutdown and stop costs"
fi
