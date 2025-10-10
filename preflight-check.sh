#!/bin/bash
# Pre-flight check - verify system is ready

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

errors=0

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║         ListLift AI - Pre-Flight Check          ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Check API keys
echo -e "${BLUE}Checking API Keys...${NC}"

if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo -e "${RED}✗ ANTHROPIC_API_KEY not set${NC}"
    echo -e "  Set it with: ${YELLOW}export ANTHROPIC_API_KEY='sk-ant-...'${NC}"
    errors=$((errors + 1))
else
    echo -e "${GREEN}✓ ANTHROPIC_API_KEY found${NC}"
fi

# Check Runloop key
RUNLOOP_KEY="ak_31CVQbjyf6AUt182lOKjg"
echo -e "${GREEN}✓ RUNLOOP_API_KEY configured${NC}"

echo ""

# Check tools
echo -e "${BLUE}Checking Required Tools...${NC}"

if command -v node &> /dev/null; then
    version=$(node --version)
    echo -e "${GREEN}✓ Node.js ${version}${NC}"
else
    echo -e "${RED}✗ Node.js not found${NC}"
    echo -e "  Install from: ${YELLOW}https://nodejs.org/${NC}"
    errors=$((errors + 1))
fi

if command -v npm &> /dev/null; then
    version=$(npm --version)
    echo -e "${GREEN}✓ npm ${version}${NC}"
else
    echo -e "${RED}✗ npm not found${NC}"
    errors=$((errors + 1))
fi

if command -v curl &> /dev/null; then
    echo -e "${GREEN}✓ curl found${NC}"
else
    echo -e "${RED}✗ curl not found${NC}"
    errors=$((errors + 1))
fi

if command -v jq &> /dev/null; then
    echo -e "${GREEN}✓ jq found${NC}"
else
    echo -e "${YELLOW}⚠ jq not found (will auto-install)${NC}"
fi

echo ""

# Check files
echo -e "${BLUE}Checking Project Files...${NC}"

files=(
    "run.sh"
    "start-agents.sh"
    "cleanup-devboxes.sh"
    "monitor-server.js"
    "RUNLOOP_PROMPTS.md"
)

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓ $file${NC}"
    else
        echo -e "${RED}✗ $file missing${NC}"
        errors=$((errors + 1))
    fi
done

# Check executables
if [ -x "run.sh" ]; then
    echo -e "${GREEN}✓ run.sh is executable${NC}"
else
    echo -e "${YELLOW}⚠ run.sh not executable (fixing...)${NC}"
    chmod +x run.sh
fi

if [ -x "start-agents.sh" ]; then
    echo -e "${GREEN}✓ start-agents.sh is executable${NC}"
else
    echo -e "${YELLOW}⚠ start-agents.sh not executable (fixing...)${NC}"
    chmod +x start-agents.sh
fi

if [ -x "cleanup-devboxes.sh" ]; then
    echo -e "${GREEN}✓ cleanup-devboxes.sh is executable${NC}"
else
    echo -e "${YELLOW}⚠ cleanup-devboxes.sh not executable (fixing...)${NC}"
    chmod +x cleanup-devboxes.sh
fi

echo ""

# Check Runloop API connectivity
echo -e "${BLUE}Checking Runloop API...${NC}"

api_response=$(curl -s -w "%{http_code}" -o /dev/null \
    -H "Authorization: Bearer ${RUNLOOP_KEY}" \
    https://api.runloop.ai/v1/devboxes)

if [ "$api_response" = "200" ]; then
    echo -e "${GREEN}✓ Runloop API accessible${NC}"
else
    echo -e "${RED}✗ Runloop API returned ${api_response}${NC}"
    errors=$((errors + 1))
fi

echo ""

# Check Anthropic API
if [ -n "$ANTHROPIC_API_KEY" ]; then
    echo -e "${BLUE}Checking Anthropic API...${NC}"
    
    anthropic_response=$(curl -s -w "%{http_code}" -o /dev/null \
        -H "x-api-key: ${ANTHROPIC_API_KEY}" \
        -H "anthropic-version: 2023-06-01" \
        https://api.anthropic.com/v1/messages)
    
    if [ "$anthropic_response" = "400" ] || [ "$anthropic_response" = "200" ]; then
        echo -e "${GREEN}✓ Anthropic API key valid${NC}"
    else
        echo -e "${RED}✗ Anthropic API returned ${anthropic_response}${NC}"
        echo -e "  Check your API key at: ${YELLOW}https://console.anthropic.com/${NC}"
        errors=$((errors + 1))
    fi
    echo ""
fi

# Summary
echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                   Summary                        ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

if [ $errors -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! Ready to deploy.${NC}"
    echo ""
    echo -e "${BLUE}Run this command to start:${NC}"
    echo -e "  ${YELLOW}./run.sh${NC}"
    echo ""
    exit 0
else
    echo -e "${RED}✗ Found $errors error(s). Please fix them before running.${NC}"
    echo ""
    exit 1
fi
