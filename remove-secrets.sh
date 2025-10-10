#!/bin/bash
# Emergency script to remove secrets from git history

echo "🚨 REMOVING SECRETS FROM GIT HISTORY"
echo "======================================"

# Files/directories to remove
SENSITIVE_FILES=(
    ".env.bak"
    "agent-*-output/"
    "test-curl-api.sh"
    "*REFERENCE*.md"
    "*SETUP*.md"
)

echo "Step 1: Remove from working directory"
rm -f .env.bak 2>/dev/null
rm -rf agent-*-output/ 2>/dev/null
rm -f test-curl-api.sh 2>/dev/null
rm -f *REFERENCE*.md *SETUP*.md 2>/dev/null
rm -rf .next/ 2>/dev/null

echo "Step 2: Remove from git cache"
git rm --cached .env.bak 2>/dev/null || true
git rm --cached -r agent-*-output/ 2>/dev/null || true  
git rm --cached test-curl-api.sh 2>/dev/null || true
git rm --cached *REFERENCE*.md *SETUP*.md 2>/dev/null || true
git rm --cached -r .next/ 2>/dev/null || true
git rm --cached -r app-frontend/.next/ 2>/dev/null || true

echo "Step 3: Commit .gitignore update"
git add .gitignore
git commit -m "SECURITY: Update .gitignore to prevent secret commits

- Block all .env.* files except .env.example
- Ignore backup files (*.bak, *.backup)
- Ignore shell scripts that may contain API keys
- Ignore agent output directories
- Ignore build artifacts (.next/, dist/)
- Block documentation files that may contain setup details"

echo ""
echo "⚠️  IMPORTANT: Git history still contains secrets!"
echo "You must use git-filter-repo or BFG to remove from history:"
echo ""
echo "Option 1 - Using git filter-repo (recommended):"
echo "  brew install git-filter-repo"
echo "  git filter-repo --path .env.bak --invert-paths"
echo "  git filter-repo --path agent-7-output/call_api.sh --invert-paths"
echo "  git filter-repo --path test-curl-api.sh --invert-paths"
echo ""
echo "Option 2 - Using BFG:"
echo "  brew install bfg"  
echo "  bfg --delete-files .env.bak"
echo "  bfg --delete-folders agent-*-output"
echo ""
echo "After cleaning history:"
echo "  git push origin main --force"
echo ""
echo "⚠️  ROTATE ALL EXPOSED API KEYS IMMEDIATELY!"
echo "  - Anthropic API key"
echo "  - Groq API key"
