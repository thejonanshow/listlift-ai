#!/bin/bash
# Cleanup script for stuck devboxes
# Shuts down all running Runloop devboxes

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Cleaning up Runloop devboxes...${NC}"
echo ""

# Get all devboxes
response=$(curl -s -X GET "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json")

# Extract devbox count
devbox_count=$(echo "$response" | jq '.devboxes | length')

if [ "$devbox_count" -eq 0 ]; then
    echo -e "${GREEN}No devboxes found. Nothing to clean up.${NC}"
    exit 0
fi

echo -e "${YELLOW}Found ${devbox_count} devbox(es)${NC}"
echo ""

# Parse each devbox using jq
echo "$response" | jq -r '.devboxes[] | "\(.id)|\(.status)|\(.name)"' | while IFS='|' read id status name; do
    
    if [ "$status" = "running" ] || [ "$status" = "provisioning" ]; then
        echo -e "${YELLOW}Shutting down: ${name} (${id}) [${status}]${NC}"
        
        curl -s -X POST "${API_BASE}/devboxes/${id}/shutdown" \
            -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
            -H "Content-Type: application/json" > /dev/null
        
        echo -e "${GREEN}  ✓ Shutdown initiated${NC}"
    else
        echo -e "${BLUE}Skipping: ${name} (${id}) [${status}]${NC}"
    fi
done

echo ""
echo -e "${GREEN}✓ Cleanup complete${NC}"
echo ""
echo -e "${BLUE}Note: It may take a few moments for devboxes to fully shut down${NC}"
