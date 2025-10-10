#!/bin/bash
# Master test runner - runs all tests in order
# Run this before deploying agents

set -e

PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"
cd "$PROJECT_DIR"

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}╔════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   ListLift AI - Complete Test Suite          ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════╝${NC}"
echo ""

# Test 1: System configuration
echo -e "${BLUE}[1/3] Running system tests...${NC}"
if ./test-system.sh; then
    echo -e "${GREEN}✓ System tests passed${NC}"
else
    echo -e "${RED}✗ System tests failed - fix configuration first${NC}"
    exit 1
fi

echo ""
echo "─────────────────────────────────────────────────"
echo ""

# Test 2: aider integration (optional but recommended)
echo -e "${BLUE}[2/3] Testing aider integration...${NC}"
echo "This will create a test devbox and run aider (~3 minutes)"
read -p "Run aider test? (y/N) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    if ./test-aider.sh; then
        echo -e "${GREEN}✓ aider test passed${NC}"
    else
        echo -e "${RED}✗ aider test failed${NC}"
        echo ""
        echo "This may indicate:"
        echo "  - API key issues"
        echo "  - aider command syntax errors"
        echo "  - Blueprint problems"
        echo ""
        read -p "Continue anyway? (y/N) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
else
    echo "Skipping aider integration test"
fi

echo ""
echo "─────────────────────────────────────────────────"
echo ""

# Test 3: Syntax validation
echo -e "${BLUE}[3/3] Validating bash syntax...${NC}"

if bash -n start-agents.sh; then
    echo -e "${GREEN}✓ start-agents.sh syntax valid${NC}"
else
    echo -e "${RED}✗ start-agents.sh has syntax errors${NC}"
    exit 1
fi

if bash -n create-blueprint-v2.sh; then
    echo -e "${GREEN}✓ create-blueprint-v2.sh syntax valid${NC}"
else
    echo -e "${RED}✗ create-blueprint-v2.sh has syntax errors${NC}"
    exit 1
fi

echo ""
echo "─────────────────────────────────────────────────"
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║          ✓ All Tests Passed!                  ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════╝${NC}"
echo ""
echo "System is ready to run agents."
echo ""
echo "Next steps:"
echo "  ./start-agents.sh      - Start all 7 agents"
echo "  http://localhost:3999  - Monitor dashboard"
echo ""
