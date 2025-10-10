#!/bin/bash
# Quick setup script to get the essential API keys for deployment

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        Quick API Key Setup                       ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Load existing environment
if [ -f ".env" ]; then
    source .env
    echo -e "${GREEN}✓ Environment loaded${NC}"
fi

# Function to update env file
update_env() {
    local key="$1"
    local value="$2"

    if grep -q "^$key=" .env 2>/dev/null; then
        sed -i.bak "s/^$key=.*/$key=$value/" .env
    else
        echo "$key=$value" >> .env
    fi
}

# Check GROQ_API_KEY
if [ -z "$GROQ_API_KEY" ] || [ "$GROQ_API_KEY" = "your_groq_api_key" ]; then
    echo -e "${YELLOW}GROQ API Key Required${NC}"
    echo "Get your key from: https://console.groq.com/keys"
    echo ""
    read -p "Enter your Groq API key: " groq_key

    if [ -n "$groq_key" ]; then
        update_env "GROQ_API_KEY" "$groq_key"
        export GROQ_API_KEY="$groq_key"
        echo -e "${GREEN}✓ GROQ API key configured${NC}"
    else
        echo -e "${RED}ERROR: GROQ API key is required${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ GROQ API key already configured${NC}"
fi

# Check ANTHROPIC_API_KEY
if [ -z "$ANTHROPIC_API_KEY" ] || [ "$ANTHROPIC_API_KEY" = "your_anthropic_api_key" ]; then
    echo -e "${YELLOW}Anthropic API Key Required${NC}"
    echo "Get your key from: https://console.anthropic.com/"
    echo ""
    read -p "Enter your Anthropic API key: " anthropic_key

    if [ -n "$anthropic_key" ]; then
        update_env "ANTHROPIC_API_KEY" "$anthropic_key"
        export ANTHROPIC_API_KEY="$anthropic_key"
        echo -e "${GREEN}✓ Anthropic API key configured${NC}"
    else
        echo -e "${RED}ERROR: Anthropic API key is required${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ Anthropic API key already configured${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Setup Complete!                     ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Next step:${NC}"
echo -e "  Run ${YELLOW}./start-agents.sh${NC} to continue deployment"
echo ""
