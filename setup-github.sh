#!/bin/bash
# Quick GitHub repository setup

echo "🔧 Setting up GitHub repository..."
echo ""

# Check if already has remote
if git remote get-url origin > /dev/null 2>&1; then
    echo "✓ GitHub remote already configured:"
    git remote get-url origin
    exit 0
fi

echo "Let's create your GitHub repository:"
echo ""
echo "1. Go to: https://github.com/new"
echo "2. Repository name: listlift-ai"
echo "3. Make it Private (recommended) or Public"
echo "4. Do NOT initialize with README (we have one)"
echo "5. Click 'Create repository'"
echo ""

read -p "Press ENTER after creating the repository..."

echo ""
read -p "Paste your repository URL (e.g., https://github.com/username/listlift-ai.git): " REPO_URL

# Add remote
git remote add origin "$REPO_URL"

# Create and push main branch
git branch -M main
git add .
git commit -m "Initial commit - ListLift AI setup" || echo "Already committed"
git push -u origin main

echo ""
echo "✅ GitHub repository configured!"
echo "   Repository: $REPO_URL"
echo ""
echo "🚀 Now run: ./start-agents.sh"
