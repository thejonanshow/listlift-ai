#!/bin/bash
# Quick test of Runloop API

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"

# Get the most recent devbox
echo "Fetching devboxes..."
DEVBOX_ID=$(curl -s -X GET "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.devboxes[0].id')

echo "Using devbox: $DEVBOX_ID"

# Get its status
STATUS=$(curl -s -X GET "${API_BASE}/devboxes/${DEVBOX_ID}" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')

echo "Status: $STATUS"

if [ "$STATUS" != "running" ]; then
    echo "ERROR: Devbox is not running!"
    exit 1
fi

# Try a simple command
echo ""
echo "Testing simple echo command..."
RESPONSE=$(curl -s -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/execute_sync" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d '{"command": "echo hello world"}')

echo "Response:"
echo "$RESPONSE" | jq .

echo ""
echo "Stdout:"
echo "$RESPONSE" | jq -r '.stdout'

echo ""
echo "Exit code:"
echo "$RESPONSE" | jq -r '.exit_status // .exit_code'
