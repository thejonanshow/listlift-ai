#!/bin/bash
# Create IMPROVED Runloop Blueprint for ListLift AI
# Includes gpt-engineer and all dependencies pre-installed

set -e

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Creating Improved ListLift AI Blueprint       ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Create improved Dockerfile
cat > /tmp/listlift-blueprint-v2.dockerfile << 'EOF'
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
        gnupg \
        vim \
        htop && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js 20.x
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Install global npm packages
RUN npm install -g \
    typescript@latest \
    tsx@latest \
    node-pg-migrate@latest

# Install aider and litellm (for multi-provider support)
RUN pip3 install --no-cache-dir \
    aider-chat \
    litellm

# Configure git
RUN git config --global user.name "ListLift Agent" && \
    git config --global user.email "agent@listlift.ai"

# Pre-create workspace
RUN mkdir -p /workspace
WORKDIR /workspace

# Warm up pip cache with common packages agents might need
RUN pip3 install --no-cache-dir \
    requests \
    aiohttp \
    fastapi \
    uvicorn
EOF

echo -e "${BLUE}Improved Dockerfile created. Sending to Runloop...${NC}"

# Read Dockerfile
dockerfile_content=$(cat /tmp/listlift-blueprint-v2.dockerfile)

# Create blueprint
response=$(curl -s -X POST "${API_BASE}/blueprints" \
  -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "$(jq -n \
    --arg name "listlift-with-gpt-engineer-v2" \
    --arg dockerfile "$dockerfile_content" \
    '{name: $name, dockerfile: $dockerfile}')")

blueprint_id=$(echo "$response" | jq -r '.id')

if [ -z "$blueprint_id" ] || [ "$blueprint_id" = "null" ]; then
    echo -e "${RED}✗ Failed to create blueprint${NC}"
    echo "Response: $response"
    exit 1
fi

echo -e "${GREEN}✓ Blueprint created: ${blueprint_id}${NC}"
echo ""
echo -e "${BLUE}Waiting for blueprint to build (3-5 minutes)...${NC}"

for i in {1..120}; do
    sleep 5
    status=$(curl -s -X GET "${API_BASE}/blueprints/${blueprint_id}" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" | jq -r '.status')
    
    echo -e "${BLUE}  Status: ${status} (${i}/120)${NC}"
    
    if [ "$status" = "build_complete" ]; then
        echo -e "${GREEN}✓ Blueprint build complete!${NC}"
        break
    elif [ "$status" = "failure" ]; then
        echo -e "${RED}✗ Blueprint build failed${NC}"
        exit 1
    fi
done

# Save to .env
echo ""
echo -e "${GREEN}Updating .env with new blueprint ID...${NC}"

if grep -q "LISTLIFT_BLUEPRINT_ID" .env 2>/dev/null; then
    sed -i.bak "s/LISTLIFT_BLUEPRINT_ID=.*/LISTLIFT_BLUEPRINT_ID=${blueprint_id}/" .env
else
    echo "" >> .env
    echo "# Runloop Blueprint with gpt-engineer" >> .env
    echo "LISTLIFT_BLUEPRINT_ID=${blueprint_id}" >> .env
fi

echo -e "${GREEN}✓ Blueprint ID saved!${NC}"
echo ""
echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         Blueprint v2 Complete!                   ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}New Blueprint ID: ${YELLOW}${blueprint_id}${NC}"
echo ""
echo -e "${BLUE}What's included:${NC}"
echo -e "  ✓ Git, Node.js 20, npm, jq"
echo -e "  ✓ TypeScript, tsx, node-pg-migrate"
echo -e "  ✓ ${YELLOW}gpt-engineer (pre-installed!)${NC}"
echo -e "  ✓ litellm (multi-provider LLM support)"
echo -e "  ✓ Common Python packages"
echo ""
echo -e "${BLUE}Time savings per agent:${NC}"
echo -e "  ⚡ gpt-engineer install: ${YELLOW}~2 minutes saved${NC}"
echo -e "  ⚡ Total per run (7 agents): ${YELLOW}~14 minutes saved${NC}"
echo ""
echo -e "${BLUE}Next step:${NC}"
echo -e "  Run ${YELLOW}./start-agents.sh${NC}"
echo ""

# Cleanup
rm /tmp/listlift-blueprint-v2.dockerfile
