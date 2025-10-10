#!/bin/bash

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"

echo "╔═══════════════════════════════════════════════════╗"
echo "║   ListLift AI - Suspended Devbox Manager          ║"
echo "╚═══════════════════════════════════════════════════╝"
echo ""

# List all devboxes
echo "Fetching devboxes..."
RESPONSE=$(curl -s "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}")

# Parse and display suspended devboxes
SUSPENDED=$(echo "$RESPONSE" | jq -r '.devboxes[] | select(.status == "suspended") | "\(.id)|\(.name)|\(.create_time_ms)"')

# Also show running devboxes (they cost more!)
RUNNING=$(echo "$RESPONSE" | jq -r '.devboxes[] | select(.status == "running") | "\(.id)|\(.name)|\(.create_time_ms)"')

if [ -z "$SUSPENDED" ] && [ -z "$RUNNING" ]; then
    echo "✓ No suspended or running devboxes found"
    echo "  Cost: $0/hour"
    exit 0
fi

if [ -n "$SUSPENDED" ]; then
    echo "Suspended Devboxes:"
    echo "═══════════════════════════════════════════════════"
    echo ""

    COUNT=0
    while IFS='|' read -r id name created; do
        COUNT=$((COUNT + 1))
        echo "[$COUNT] $name"
        echo "    ID: $id"
        echo "    Created: $(date -r $((created / 1000)) '+%Y-%m-%d %H:%M:%S')"
        echo "    Estimated cost: ~$0.01-0.04/hour"
        echo ""
    done <<< "$SUSPENDED"

    TOTAL_COST_LOW=$(echo "$COUNT * 0.01" | bc)
    TOTAL_COST_HIGH=$(echo "$COUNT * 0.04" | bc)

    echo "Suspended Total: $COUNT devbox(es)"
    echo "Estimated hourly cost: \$$TOTAL_COST_LOW - \$$TOTAL_COST_HIGH"
    echo ""
fi

if [ -n "$RUNNING" ]; then
    echo "⚠️  Running Devboxes (HIGH COST!):"
    echo "═══════════════════════════════════════════════════"
    echo ""

    RUNNING_COUNT=0
    while IFS='|' read -r id name created; do
        RUNNING_COUNT=$((RUNNING_COUNT + 1))
        echo "[$RUNNING_COUNT] $name"
        echo "    ID: $id"
        echo "    Created: $(date -r $((created / 1000)) '+%Y-%m-%d %H:%M:%S')"
        echo "    Cost: ~$0.10-0.20/hour (ACTIVE)"
        echo ""
    done <<< "$RUNNING"

    RUNNING_COST_LOW=$(echo "$RUNNING_COUNT * 0.10" | bc)
    RUNNING_COST_HIGH=$(echo "$RUNNING_COUNT * 0.20" | bc)

    echo "Running Total: $RUNNING_COUNT devbox(es)"
    echo "Estimated hourly cost: \$$RUNNING_COST_LOW - \$$RUNNING_COST_HIGH"
    echo ""
fi

# Calculate total
TOTAL_DEVICES=$((${COUNT:-0} + ${RUNNING_COUNT:-0}))
TOTAL_LOW=$(echo "${TOTAL_COST_LOW:-0} + ${RUNNING_COST_LOW:-0}" | bc)
TOTAL_HIGH=$(echo "${TOTAL_COST_HIGH:-0} + ${RUNNING_COST_HIGH:-0}" | bc)

echo "═══════════════════════════════════════════════════"
echo "Grand Total: $TOTAL_DEVICES devbox(es)"
echo "Estimated hourly cost: \$$TOTAL_LOW - \$$TOTAL_HIGH"
echo "Estimated daily cost (24h): \$$(echo "$TOTAL_LOW * 24" | bc) - \$$(echo "$TOTAL_HIGH * 24" | bc)"
echo "Estimated monthly cost (30d): \$$(echo "$TOTAL_LOW * 720" | bc) - \$$(echo "$TOTAL_HIGH * 720" | bc)"
echo ""

# Prompt for action
echo "Actions:"
echo "  [1] Shutdown ALL devboxes (suspended + running)"
echo "  [2] Shutdown only RUNNING devboxes"
echo "  [3] Shutdown only SUSPENDED devboxes"
echo "  [4] Resume specific devbox"
echo "  [Q] Quit (no changes)"
echo ""
read -p "Choose action: " ACTION

case $ACTION in
    1)
        echo ""
        echo "Shutting down ALL devboxes..."
        ALL_IDS=$(echo "$RESPONSE" | jq -r '.devboxes[] | select(.status == "suspended" or .status == "running") | .id')
        while IFS= read -r id; do
            echo "  Shutting down $id..."
            curl -s -X POST "${API_BASE}/devboxes/${id}/shutdown" \
                -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
            echo "    ✓ Shutdown complete"
        done <<< "$ALL_IDS"
        echo ""
        echo "✓ All devboxes shut down"
        echo "  New hourly cost: $0"
        ;;
    2)
        echo ""
        echo "Shutting down RUNNING devboxes..."
        while IFS='|' read -r id name created; do
            echo "  Shutting down $name ($id)..."
            curl -s -X POST "${API_BASE}/devboxes/${id}/shutdown" \
                -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
            echo "    ✓ Shutdown complete"
        done <<< "$RUNNING"
        echo ""
        echo "✓ All running devboxes shut down"
        ;;
    3)
        echo ""
        echo "Shutting down SUSPENDED devboxes..."
        while IFS='|' read -r id name created; do
            echo "  Shutting down $name ($id)..."
            curl -s -X POST "${API_BASE}/devboxes/${id}/shutdown" \
                -H "Authorization: Bearer ${RUNLOOP_API_KEY}" > /dev/null
            echo "    ✓ Shutdown complete"
        done <<< "$SUSPENDED"
        echo ""
        echo "✓ All suspended devboxes shut down"
        ;;
    4)
        echo ""
        read -p "Enter devbox ID to resume: " DEVBOX_ID
        if [ -n "$DEVBOX_ID" ]; then
            echo "Resuming devbox $DEVBOX_ID..."
            curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/resume" \
                -H "Authorization: Bearer ${RUNLOOP_API_KEY}"
            echo "✓ Devbox resumed"
        else
            echo "Invalid ID"
        fi
        ;;
    Q|q)
        echo "No changes made"
        ;;
    *)
        echo "Invalid option"
        ;;
esac
