#!/bin/bash
# Quick verification that everything is ready

cd /Users/jonan/src/claudebox/listlift-ai

echo "ListLift AI - Pre-flight Check"
echo "==============================="
echo ""

# Check files
echo "✓ Checking required files..."
files=(
    "run.sh"
    "start-agents.sh"
    "cleanup-devboxes.sh"
    "monitor-server.js"
    "RUNLOOP_PROMPTS.md"
    "README.md"
    "COMPLETE_SOLUTION.md"
)

for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✓ $file"
    else
        echo "  ✗ $file MISSING"
        exit 1
    fi
done

echo ""
echo "✓ Checking executables..."
for script in run.sh start-agents.sh cleanup-devboxes.sh; do
    if [ -x "$script" ]; then
        echo "  ✓ $script is executable"
    else
        echo "  ✗ $script not executable"
        chmod +x "$script"
        echo "    → Fixed"
    fi
done

echo ""
echo "✓ Checking environment..."

if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "  ✗ ANTHROPIC_API_KEY not set"
    echo ""
    echo "    Set it with:"
    echo "    export ANTHROPIC_API_KEY='sk-ant-your-key-here'"
    echo ""
    exit 1
else
    echo "  ✓ ANTHROPIC_API_KEY is set"
fi

echo ""
echo "✓ Checking dependencies..."

if command -v node &> /dev/null; then
    echo "  ✓ node $(node --version)"
else
    echo "  ✗ node not found"
    exit 1
fi

if command -v npm &> /dev/null; then
    echo "  ✓ npm $(npm --version)"
else
    echo "  ✗ npm not found"
    exit 1
fi

if command -v curl &> /dev/null; then
    echo "  ✓ curl available"
else
    echo "  ✗ curl not found"
    exit 1
fi

if command -v jq &> /dev/null; then
    echo "  ✓ jq available"
else
    echo "  ⚠ jq not found (will be installed automatically)"
fi

echo ""
echo "==============================="
echo "✅ ALL CHECKS PASSED"
echo "==============================="
echo ""
echo "Ready to run!"
echo ""
echo "Start with:"
echo "  ./run.sh"
echo ""
