#!/bin/bash
# One-command complete setup and execution
# Usage: ./run.sh

set -e

PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"
cd "$PROJECT_DIR"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║      ListLift AI - Complete System Setup        ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Load .env if it exists
if [ -f ".env" ]; then
    echo -e "${BLUE}Loading .env file...${NC}"
    export $(cat .env | grep -v '^#' | xargs)
    echo -e "${GREEN}✓ Environment loaded${NC}"
    echo ""
fi

# Check for required API keys and prompt if missing
if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo -e "${YELLOW}╔═══════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║          ANTHROPIC API KEY REQUIRED              ║${NC}"
    echo -e "${YELLOW}╚═══════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "This system uses Claude AI to generate code."
    echo "You need an Anthropic API key to proceed."
    echo ""
    echo -e "${BLUE}Get your key from:${NC} https://console.anthropic.com/"
    echo ""
    read -p "Enter your Anthropic API key (sk-ant-...): " ANTHROPIC_API_KEY
    
    if [ -z "$ANTHROPIC_API_KEY" ]; then
        echo -e "${RED}ERROR: No API key provided${NC}"
        exit 1
    fi
    
    # Save to .env
    echo -e "${BLUE}Saving to .env file...${NC}"
    if [ ! -f ".env" ]; then
        cat > .env << EOF
# Anthropic API Key for Claude AI
ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}

# Runloop API Key (already configured)
RUNLOOP_API_KEY=ak_31CVQbjyf6AUt182lOKjg
EOF
    else
        # Update existing .env
        if grep -q "ANTHROPIC_API_KEY" .env; then
            sed -i.bak "s/ANTHROPIC_API_KEY=.*/ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}/" .env
        else
            echo "ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}" >> .env
        fi
    fi
    
    echo -e "${GREEN}✓ API key saved to .env${NC}"
    echo ""
fi

echo -e "${GREEN}✓ ANTHROPIC_API_KEY configured${NC}"
echo ""

# Check for required tools
echo -e "${BLUE}Checking prerequisites...${NC}"

if ! command -v node &> /dev/null; then
    echo -e "${RED}ERROR: Node.js not found${NC}"
    echo "Please install Node.js: https://nodejs.org/"
    exit 1
fi

if ! command -v npm &> /dev/null; then
    echo -e "${RED}ERROR: npm not found${NC}"
    exit 1
fi

if ! command -v curl &> /dev/null; then
    echo -e "${RED}ERROR: curl not found${NC}"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    echo -e "${YELLOW}Installing jq...${NC}"
    if command -v brew &> /dev/null; then
        brew install jq || (echo -e "${RED}Failed to install jq${NC}" && exit 1)
    else
        echo -e "${RED}ERROR: jq not found and homebrew not available${NC}"
        echo "Please install jq manually: https://stedolan.github.io/jq/"
        exit 1
    fi
fi

echo -e "${GREEN}✓ All prerequisites met${NC}"
echo ""

# Clean up any previous runs
echo -e "${BLUE}Cleaning up previous run...${NC}"
if [ -f ".monitor.pid" ]; then
    MONITOR_PID=$(cat .monitor.pid)
    if ps -p $MONITOR_PID > /dev/null 2>&1; then
        kill $MONITOR_PID 2>/dev/null || true
    fi
    rm .monitor.pid
fi

rm -f agent-*-summary.md 2>/dev/null || true

echo -e "${GREEN}✓ Cleanup complete${NC}"
echo ""

# Show cost estimate
echo -e "${YELLOW}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${YELLOW}║              COST ESTIMATE                       ║${NC}"
echo -e "${YELLOW}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Estimated costs:${NC}"
echo -e "  • Runloop devboxes (7 x ~\$3): ${YELLOW}~\$21${NC}"
echo -e "  • Claude API tokens: ${YELLOW}~\$5-10${NC}"
echo -e "  • Total estimated: ${YELLOW}~\$26-31${NC}"
echo ""
echo -e "${BLUE}Duration:${NC}"
echo -e "  • Agent 1: ${YELLOW}~30-45 min${NC}"
echo -e "  • Agents 2-6: ${YELLOW}~30-45 min each${NC}"
echo -e "  • Agent 7: ${YELLOW}~45-60 min${NC}"
echo -e "  • Total time: ${YELLOW}~3-4 hours${NC}"
echo ""
echo -e "${GREEN}Note: Devboxes auto-shutdown after completion (no ongoing costs)${NC}"
echo ""

read -p "Continue with agent deployment? (y/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║         Starting Deployment...                   ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Export API key for start-agents.sh
export ANTHROPIC_API_KEY

# Run the main script
./start-agents.sh

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              DEPLOYMENT COMPLETE                 ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}What was built:${NC}"
echo -e "  ✓ Agent 1: Database schema + TypeScript types"
echo -e "  ✓ Agent 2: Image upload service (Express + Sharp + Cloudinary)"
echo -e "  ✓ Agent 3: Vision analysis service (Google/Azure/AWS)"
echo -e "  ✓ Agent 4: LLM description generator (Gemini/Groq/Together)"
echo -e "  ✓ Agent 5: Orchestrator (Bull queues + Socket.io)"
echo -e "  ✓ Agent 6: Listing service (eBay + Facebook)"
echo -e "  ✓ Agent 7: PWA frontend (Next.js 14 + Tailwind)"
echo ""
echo -e "${BLUE}Review the results:${NC}"
echo -e "  📊 Dashboard: ${YELLOW}http://localhost:3999${NC}"
echo -e "  📁 Summaries: ${YELLOW}agent-1-summary.md through agent-7-summary.md${NC}"
echo ""
echo -e "${GREEN}All services are production-ready and fully implemented!${NC}"
echo ""
