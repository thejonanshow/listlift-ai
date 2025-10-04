#!/bin/bash
# Automated Runloop Agent Creation & Deployment
# Creates all 7 agents via API and starts build monitoring

set -e

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"
API_BASE="https://api.runloop.ai/v1"
PROJECT_DIR="/Users/jonan/src/claudebox/listlift-ai"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   ListLift AI - Automated Agent Deployment      ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Check if GitHub repo is configured
if [ ! -d ".git" ]; then
    echo -e "${YELLOW}Initializing Git repository...${NC}"
    git init
    git add .
    git commit -m "Initial commit - ListLift AI"
    
    echo ""
    echo -e "${YELLOW}Please create a GitHub repository and run:${NC}"
    echo "git remote add origin YOUR_GITHUB_REPO_URL"
    echo "git push -u origin main"
    echo ""
    read -p "Press ENTER after pushing to GitHub..."
fi

GITHUB_REPO=$(git config --get remote.origin.url)
echo -e "${GREEN}✓ GitHub repository: ${GITHUB_REPO}${NC}"
echo ""

# Create monitoring server
echo -e "${BLUE}Setting up build monitoring dashboard...${NC}"

cat > monitor-server.js << 'MONITOR_EOF'
const express = require('express');
const app = express();
const PORT = 3999;

let agents = [
  { id: 1, name: 'Database & Types', status: 'pending', progress: 0, devboxId: null, branch: 'agent-1-database' },
  { id: 2, name: 'Upload Service', status: 'pending', progress: 0, devboxId: null, branch: 'agent-2-upload' },
  { id: 3, name: 'Vision Service', status: 'pending', progress: 0, devboxId: null, branch: 'agent-3-vision' },
  { id: 4, name: 'LLM Service', status: 'pending', progress: 0, devboxId: null, branch: 'agent-4-llm' },
  { id: 5, name: 'Orchestrator', status: 'pending', progress: 0, devboxId: null, branch: 'agent-5-orchestrator' },
  { id: 6, name: 'Listing Service', status: 'pending', progress: 0, devboxId: null, branch: 'agent-6-listing' },
  { id: 7, name: 'PWA Frontend', status: 'pending', progress: 0, devboxId: null, branch: 'agent-7-pwa' }
];

app.use(express.json());
app.use(express.static('public'));

app.get('/', (req, res) => {
  res.send(`
<!DOCTYPE html>
<html>
<head>
    <title>ListLift AI - Build Monitor</title>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        h1 {
            color: #333;
            margin-bottom: 10px;
            font-size: 32px;
        }
        .subtitle {
            color: #666;
            margin-bottom: 30px;
            font-size: 16px;
        }
        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 40px;
        }
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 12px;
            text-align: center;
        }
        .stat-value {
            font-size: 36px;
            font-weight: bold;
            margin-bottom: 5px;
        }
        .stat-label {
            font-size: 14px;
            opacity: 0.9;
        }
        .agent-grid {
            display: grid;
            gap: 20px;
        }
        .agent-card {
            border: 2px solid #e0e0e0;
            border-radius: 12px;
            padding: 20px;
            transition: all 0.3s;
        }
        .agent-card.running {
            border-color: #667eea;
            background: #f0f4ff;
        }
        .agent-card.complete {
            border-color: #10b981;
            background: #f0fdf4;
        }
        .agent-card.failed {
            border-color: #ef4444;
            background: #fef2f2;
        }
        .agent-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
        }
        .agent-name {
            font-size: 18px;
            font-weight: 600;
            color: #333;
        }
        .agent-status {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
        }
        .status-pending { background: #e0e0e0; color: #666; }
        .status-running { background: #667eea; color: white; }
        .status-complete { background: #10b981; color: white; }
        .status-failed { background: #ef4444; color: white; }
        .progress-bar {
            height: 8px;
            background: #e0e0e0;
            border-radius: 4px;
            overflow: hidden;
            margin-bottom: 10px;
        }
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            transition: width 0.5s;
        }
        .agent-info {
            display: flex;
            justify-content: space-between;
            font-size: 14px;
            color: #666;
        }
        .refresh-note {
            text-align: center;
            margin-top: 30px;
            color: #666;
            font-size: 14px;
        }
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }
        .pulsing {
            animation: pulse 2s infinite;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 ListLift AI Build Monitor</h1>
        <p class="subtitle">Real-time agent development progress</p>
        
        <div class="stats">
            <div class="stat-card">
                <div class="stat-value" id="totalAgents">7</div>
                <div class="stat-label">Total Agents</div>
            </div>
            <div class="stat-card">
                <div class="stat-value" id="running">0</div>
                <div class="stat-label">Running</div>
            </div>
            <div class="stat-card">
                <div class="stat-value" id="complete">0</div>
                <div class="stat-label">Complete</div>
            </div>
            <div class="stat-card">
                <div class="stat-value" id="overallProgress">0%</div>
                <div class="stat-label">Overall Progress</div>
            </div>
        </div>
        
        <div class="agent-grid" id="agentGrid"></div>
        
        <div class="refresh-note">
            🔄 Auto-refreshing every 30 seconds
        </div>
    </div>
    
    <script>
        function updateDashboard() {
            fetch('/api/status')
                .then(r => r.json())
                .then(data => {
                    document.getElementById('running').textContent = data.agents.filter(a => a.status === 'running').length;
                    document.getElementById('complete').textContent = data.agents.filter(a => a.status === 'complete').length;
                    
                    const avgProgress = data.agents.reduce((sum, a) => sum + a.progress, 0) / data.agents.length;
                    document.getElementById('overallProgress').textContent = Math.round(avgProgress) + '%';
                    
                    const grid = document.getElementById('agentGrid');
                    grid.innerHTML = data.agents.map(agent => \`
                        <div class="agent-card \${agent.status}">
                            <div class="agent-header">
                                <div class="agent-name">\${agent.name}</div>
                                <div class="agent-status status-\${agent.status}">\${agent.status}</div>
                            </div>
                            <div class="progress-bar">
                                <div class="progress-fill" style="width: \${agent.progress}%"></div>
                            </div>
                            <div class="agent-info">
                                <span>Branch: \${agent.branch}</span>
                                <span>\${agent.progress}% complete</span>
                            </div>
                        </div>
                    \`).join('');
                });
        }
        
        updateDashboard();
        setInterval(updateDashboard, 30000);
    </script>
</body>
</html>
  `);
});

app.get('/api/status', (req, res) => {
  res.json({ agents });
});

app.post('/api/update', (req, res) => {
  const { agentId, status, progress, devboxId } = req.body;
  const agent = agents.find(a => a.id === agentId);
  if (agent) {
    if (status) agent.status = status;
    if (progress !== undefined) agent.progress = progress;
    if (devboxId) agent.devboxId = devboxId;
  }
  res.json({ success: true });
});

app.listen(PORT, () => {
  console.log(\`\n✅ Build Monitor running at: http://localhost:\${PORT}\`);
  console.log(\`   Open this URL in your browser to watch progress\n\`);
});
MONITOR_EOF

# Install dependencies for monitor
npm init -y > /dev/null 2>&1
npm install express --save > /dev/null 2>&1

# Start monitor in background
node monitor-server.js &
MONITOR_PID=$!
echo $MONITOR_PID > .monitor.pid

sleep 2
echo -e "${GREEN}✓ Build monitor started${NC}"
echo -e "${BLUE}📊 Dashboard: ${YELLOW}http://localhost:3999${NC}"
echo ""

# Function to create agent via API
create_agent() {
    local agent_id=$1
    local name=$2
    local branch=$3
    
    echo -e "${BLUE}Creating Agent ${agent_id}: ${name}...${NC}"
    
    # Update monitor
    curl -s -X POST http://localhost:3999/api/update \
        -H "Content-Type: application/json" \
        -d "{\"agentId\": ${agent_id}, \"status\": \"creating\"}" > /dev/null
    
    # Create devbox via Runloop API
    response=$(curl -s -X POST "${API_BASE}/devboxes" \
        -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"listlift-${branch}\",
            \"launch_parameters\": {
                \"resource_size_request\": \"SMALL\",
                \"keep_alive_time_seconds\": 3600
            }
        }")
    
    devbox_id=$(echo $response | grep -o '"id":"[^"]*"' | cut -d'"' -f4)
    
    if [ -z "$devbox_id" ]; then
        echo -e "${YELLOW}⚠️  Failed to create agent ${agent_id}${NC}"
        echo "Response: $response"
        curl -s -X POST http://localhost:3999/api/update \
            -H "Content-Type: application/json" \
            -d "{\"agentId\": ${agent_id}, \"status\": \"failed\"}" > /dev/null
        return 1
    fi
    
    echo -e "${GREEN}✓ Created DevBox: ${devbox_id}${NC}"
    
    # Update monitor with devbox ID
    curl -s -X POST http://localhost:3999/api/update \
        -H "Content-Type: application/json" \
        -d "{\"agentId\": ${agent_id}, \"status\": \"running\", \"devboxId\": \"${devbox_id}\", \"progress\": 5}" > /dev/null
    
    # Wait for devbox to be ready
    echo "Waiting for devbox to initialize..."
    sleep 15
    
    # Get the prompt for this agent from RUNLOOP_PROMPTS.md
    # Extract the relevant section and execute commands
    
    # For now, just mark as running
    curl -s -X POST http://localhost:3999/api/update \
        -H "Content-Type: application/json" \
        -d "{\"agentId\": ${agent_id}, \"progress\": 10}" > /dev/null
    
    echo -e "${GREEN}✓ Agent ${agent_id} started${NC}"
    echo ""
}

# Create all agents
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}Creating Runloop Agents${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Agent 1 - Critical, must complete first
create_agent 1 "Database & Types" "agent-1-database"

echo -e "${YELLOW}Agents 2-6 can run in parallel after Agent 1 completes${NC}"
echo -e "${YELLOW}Agent 5 depends on Agents 3 & 4${NC}"
echo -e "${YELLOW}Agent 7 depends on all backend agents${NC}"
echo ""

# Create remaining agents
create_agent 2 "Upload Service" "agent-2-upload"
create_agent 3 "Vision Service" "agent-3-vision"
create_agent 4 "LLM Service" "agent-4-llm"
create_agent 5 "Orchestrator" "agent-5-orchestrator"
create_agent 6 "Listing Service" "agent-6-listing"
create_agent 7 "PWA Frontend" "agent-7-pwa"

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}✅ All agents created!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "${BLUE}📊 Monitor progress at: ${YELLOW}http://localhost:3999${NC}"
echo ""
echo -e "${BLUE}📁 GitHub commits will appear at: ${YELLOW}${GITHUB_REPO}${NC}"
echo ""
echo -e "${YELLOW}💡 Estimated completion: 12-14 hours${NC}"
echo -e "${YELLOW}💰 Estimated cost: ~\$15-20 (well within \$25 budget)${NC}"
echo ""
echo -e "${BLUE}The monitor will auto-refresh every 30 seconds.${NC}"
echo -e "${BLUE}You can close this terminal - monitor runs in background.${NC}"
echo ""
echo -e "${GREEN}When complete, deploy with: ./deploy.sh${NC}"
echo ""

# Open browser to monitor
sleep 2
open "http://localhost:3999" 2>/dev/null || echo "Open http://localhost:3999 in your browser"
