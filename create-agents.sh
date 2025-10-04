#!/bin/bash
# Create Runloop agents programmatically using the API

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"
GITHUB_REPO="YOUR_GITHUB_REPO_URL"  # Update this

echo "Creating Runloop agents for ListLift AI..."
echo "Using API Key: ${RUNLOOP_API_KEY:0:10}..."
echo ""

# Function to create agent
create_agent() {
  local name=$1
  local branch=$2
  
  echo "Creating: $name (branch: $branch)"
  
  response=$(curl -s -X POST "${API_BASE}/devboxes" \
    -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{
      \"name\": \"${name}\",
      \"repository\": \"${GITHUB_REPO}\",
      \"branch\": \"${branch}\"
    }")
  
  echo "Response: $response"
  echo ""
  sleep 2
}

# Create agents in order
echo "📦 Agent 1: Database & Types (CRITICAL - must complete first)"
create_agent "listlift-agent-1-database" "agent-1-database"

echo "⏸️  Wait for Agent 1 to complete before starting others"
echo "   Check status at: https://runloop.ai"
echo ""
read -p "Press ENTER when Agent 1 is complete..."

echo ""
echo "🚀 Starting parallel agents..."
create_agent "listlift-agent-2-upload" "agent-2-upload"
create_agent "listlift-agent-3-vision" "agent-3-vision"
create_agent "listlift-agent-4-llm" "agent-4-llm"
create_agent "listlift-agent-6-listing" "agent-6-listing"

echo "⏸️  Wait for Agents 3 & 4 to complete before Agent 5"
read -p "Press ENTER when Agents 3 & 4 are complete..."

echo ""
create_agent "listlift-agent-5-orchestrator" "agent-5-orchestrator"

echo "⏸️  Wait for all backend agents to complete before Agent 7"
read -p "Press ENTER when all backend agents are complete..."

echo ""
create_agent "listlift-agent-7-pwa" "agent-7-pwa"

echo ""
echo "✅ All agents created!"
echo ""
echo "Monitor progress at: https://runloop.ai"
echo "Estimated completion: 12-14 hours"
echo ""
echo "You'll be notified when ready to deploy."
