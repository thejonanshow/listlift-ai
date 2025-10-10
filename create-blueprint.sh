#!/bin/bash
# Create Runloop Blueprint for ListLift AI
# Quick blueprint creation to fix the deployment issue

set -e

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Check for jq
if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Installing jq...${NC}"
    if [ -x "/opt/homebrew/bin/brew" ]; then
        /opt/homebrew/bin/brew install jq
    elif [ -x "/usr/local/bin/brew" ]; then
        /usr/local/bin/brew install jq
    else
        echo -e "${RED}ERROR: jq not found${NC}"
        echo "Please install jq: https://stedolan.github.io/jq/"
        exit 1
    fi
fi

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Creating ListLift AI Base Blueprint           ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Create simple Dockerfile
cat > /tmp/listlift-blueprint.dockerfile << 'EOF'
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update -qq && \
    apt-get install -y -qq \
        git \
        curl \
        jq \
        build-essential \
        python3 \
        python3-pip \
        ca-certificates \
        gnupg && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js 20.x
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Install global npm packages
RUN npm install -g \
    typescript@latest \
    tsx@latest

# Configure git
RUN git config --global user.name "ListLift Agent" && \
    git config --global user.email "agent@listlift.ai"

# Create workspace
RUN mkdir -p /workspace
WORKDIR /workspace
EOF

echo -e "${BLUE}Creating blueprint...${NC}"

# Read Dockerfile and encode
dockerfile_content=$(cat /tmp/listlift-blueprint.dockerfile)

# Create blueprint with Dockerfile
response=$(curl -s -X POST "${API_BASE}/blueprints" \
  -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$(jq -n \
    --arg name "listlift-base-$(date +%s)" \
    --arg dockerfile "$dockerfile_content" \
    '{name: $name, dockerfile: $dockerfile}')")

blueprint_id=$(echo "$response" | jq -r '.id')
status=$(echo "$response" | jq -r '.status')

if [ -z "$blueprint_id" ] || [ "$blueprint_id" = "null" ]; then
    echo -e "${RED}✗ Failed to create blueprint${NC}"
    echo "Response: $response"
    exit 1
fi

echo -e "${GREEN}✓ Blueprint created: ${blueprint_id}${NC}"
echo -e "${BLUE}Status: ${status}${NC}"
echo ""

# Wait for blueprint to build
echo -e "${BLUE}Waiting for blueprint to build (this may take 3-5 minutes)...${NC}"

for i in {1..60}; do
    sleep 5
    check_response=$(curl -s -X GET "${API_BASE}/blueprints/${blueprint_id}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}")

    status=$(echo "$check_response" | jq -r '.status')

    echo -e "${BLUE}  Status: ${status} (check ${i}/60)${NC}"

    if [ "$status" = "ready" ] || [ "$status" = "build_complete" ]; then
        echo -e "${GREEN}✓ Blueprint build complete!${NC}"
        break
    elif [ "$status" = "failure" ]; then
        echo -e "${RED}✗ Blueprint build failed${NC}"
        echo "Response: $check_response"
        exit 1
    fi
done

if [ "$status" != "ready" ] && [ "$status" != "build_complete" ]; then
    echo -e "${YELLOW}⚠ Blueprint still building after 5 minutes${NC}"
    echo -e "${YELLOW}  Check status at: https://platform.runloop.ai/blueprints/${blueprint_id}${NC}"
fi

# Save to .env
echo ""
echo -e "${GREEN}Saving blueprint ID to .env...${NC}"

# Create .env if it doesn't exist
if [ ! -f ".env" ]; then
    touch .env
fi

if grep -q "LISTLIFT_BLUEPRINT_ID" .env 2>/dev/null; then
    sed -i.bak "s/LISTLIFT_BLUEPRINT_ID=.*/LISTLIFT_BLUEPRINT_ID=${blueprint_id}/" .env
else
    echo "" >> .env
    echo "# Runloop Blueprint (speeds up devbox creation)" >> .env
    echo "LISTLIFT_BLUEPRINT_ID=${blueprint_id}" >> .env
fi

echo -e "${GREEN}✓ Blueprint ID saved to .env${NC}"
echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Setup Complete!                     ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}Blueprint ID: ${YELLOW}${blueprint_id}${NC}"
echo -e "${GREEN}Status: ${YELLOW}${status}${NC}"
echo ""
echo -e "${BLUE}Next step:${NC}"
echo -e "  Run ${YELLOW}./start-agents.sh${NC} - the blueprint will be used automatically!"
echo ""

# Cleanup
rm /tmp/listlift-blueprint.dockerfile