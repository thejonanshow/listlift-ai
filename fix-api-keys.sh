#!/bin/bash
# Fix API keys for deployment

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        Fix API Keys for Deployment              ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Test current GROQ API key
echo -e "${BLUE}Testing current GROQ API key...${NC}"
if [ -n "$GROQ_API_KEY" ]; then
    response=$(curl -s "https://api.groq.com/openai/v1/chat/completions" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $GROQ_API_KEY" \
        -d '{"model":"llama-3.3-70b-versatile","messages":[{"role":"user","content":"test"}],"temperature":0.1,"max_tokens":1}')

    if echo "$response" | grep -q "Invalid API Key"; then
        echo -e "${RED}✗ Current GROQ API key is invalid${NC}"
        echo ""
        echo -e "${YELLOW}Please get a new GROQ API key:${NC}"
        echo "1. Visit: https://console.groq.com/keys"
        echo "2. Create a new API key"
        echo "3. Copy the key (starts with 'gsk_')"
        echo ""
        read -p "Enter your new GROQ API key: " new_groq_key

        if [ -n "$new_groq_key" ]; then
            # Update .env file
            if grep -q "^GROQ_API_KEY=" .env; then
                sed -i.bak "s/^GROQ_API_KEY=.*/GROQ_API_KEY=$new_groq_key/" .env
            else
                echo "GROQ_API_KEY=$new_groq_key" >> .env
            fi

            export GROQ_API_KEY="$new_groq_key"
            echo -e "${GREEN}✓ GROQ API key updated${NC}"
        else
            echo -e "${RED}ERROR: No API key provided${NC}"
            exit 1
        fi
    else
        echo -e "${GREEN}✓ GROQ API key is valid${NC}"
    fi
else
    echo -e "${RED}✗ GROQ API key not set${NC}"
    echo ""
    echo -e "${YELLOW}Please get a GROQ API key:${NC}"
    echo "1. Visit: https://console.groq.com/keys"
    echo "2. Create a new API key"
    echo "3. Copy the key (starts with 'gsk_')"
    echo ""
    read -p "Enter your GROQ API key: " new_groq_key

    if [ -n "$new_groq_key" ]; then
        echo "GROQ_API_KEY=$new_groq_key" >> .env
        export GROQ_API_KEY="$new_groq_key"
        echo -e "${GREEN}✓ GROQ API key set${NC}"
    else
        echo -e "${RED}ERROR: No API key provided${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              API Keys Fixed!                     ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Next step:${NC}"
echo -e "  Run ${YELLOW}./start-agents.sh${NC} to continue deployment"
echo ""
