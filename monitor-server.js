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

app.get('/', (req, res) => {
  const html = '<!DOCTYPE html><html><head><title>ListLift AI - Build Monitor</title><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>*{margin:0;padding:0;box-sizing:border-box}body{font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);min-height:100vh;padding:20px}.container{max-width:1200px;margin:0 auto;background:white;border-radius:20px;padding:40px;box-shadow:0 20px 60px rgba(0,0,0,0.3)}h1{color:#333;margin-bottom:10px;font-size:32px}.subtitle{color:#666;margin-bottom:30px;font-size:16px}.stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:20px;margin-bottom:40px}.stat-card{background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);color:white;padding:20px;border-radius:12px;text-align:center}.stat-value{font-size:36px;font-weight:bold;margin-bottom:5px}.stat-label{font-size:14px;opacity:0.9}.agent-grid{display:grid;gap:20px}.agent-card{border:2px solid #e0e0e0;border-radius:12px;padding:20px;transition:all 0.3s}.agent-card.running{border-color:#667eea;background:#f0f4ff}.agent-card.complete{border-color:#10b981;background:#f0fdf4}.agent-card.failed{border-color:#ef4444;background:#fef2f2}.agent-header{display:flex;justify-content:space-between;align-items:center;margin-bottom:15px}.agent-name{font-size:18px;font-weight:600;color:#333}.agent-status{padding:4px 12px;border-radius:20px;font-size:12px;font-weight:600;text-transform:uppercase}.status-pending{background:#e0e0e0;color:#666}.status-creating{background:#fbbf24;color:white}.status-running{background:#667eea;color:white}.status-complete{background:#10b981;color:white}.status-failed{background:#ef4444;color:white}.progress-bar{height:8px;background:#e0e0e0;border-radius:4px;overflow:hidden;margin-bottom:10px}.progress-fill{height:100%;background:linear-gradient(90deg,#667eea 0%,#764ba2 100%);transition:width 0.5s}.agent-info{display:flex;justify-content:space-between;font-size:14px;color:#666}.refresh-note{text-align:center;margin-top:30px;color:#666;font-size:14px}</style></head><body><div class="container"><h1>🚀 ListLift AI Build Monitor</h1><p class="subtitle">Real-time agent development progress</p><div class="stats"><div class="stat-card"><div class="stat-value" id="totalAgents">7</div><div class="stat-label">Total Agents</div></div><div class="stat-card"><div class="stat-value" id="running">0</div><div class="stat-label">Running</div></div><div class="stat-card"><div class="stat-value" id="complete">0</div><div class="stat-label">Complete</div></div><div class="stat-card"><div class="stat-value" id="overallProgress">0%</div><div class="stat-label">Overall Progress</div></div></div><div class="agent-grid" id="agentGrid"></div><div class="refresh-note">🔄 Auto-refreshing every 30 seconds</div></div><script>function updateDashboard(){fetch("/api/status").then(r=>r.json()).then(data=>{const running=data.agents.filter(a=>a.status==="running"||a.status==="creating").length;const complete=data.agents.filter(a=>a.status==="complete").length;document.getElementById("running").textContent=running;document.getElementById("complete").textContent=complete;const avgProgress=data.agents.reduce((sum,a)=>sum+a.progress,0)/data.agents.length;document.getElementById("overallProgress").textContent=Math.round(avgProgress)+"%";const grid=document.getElementById("agentGrid");grid.innerHTML=data.agents.map(agent=>"<div class=\\"agent-card "+agent.status+"\\"><div class=\\"agent-header\\"><div class=\\"agent-name\\">"+agent.name+"</div><div class=\\"agent-status status-"+agent.status+"\\">"+agent.status+"</div></div><div class=\\"progress-bar\\"><div class=\\"progress-fill\\" style=\\"width:"+agent.progress+"%\\"></div></div><div class=\\"agent-info\\"><span>Branch: "+agent.branch+"</span><span>"+agent.progress+"% complete</span></div></div>").join("")})}updateDashboard();setInterval(updateDashboard,30000)</script></body></html>';
  res.send(html);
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
  console.log('\n✅ Build Monitor running at: http://localhost:' + PORT);
  console.log('   Open this URL in your browser to watch progress\n');
});
