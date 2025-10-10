import express from 'express';
import { usageTracker } from '../usage-tracker.js';

export const usageRouter = express.Router();

// JSON endpoint for API calls
usageRouter.get('/usage/json', (req, res) => {
  try {
    const stats = usageTracker.getUsageStats();
    res.json({
      success: true,
      ...stats,
      warning: '🚨 Monitor these limits to avoid unexpected charges!'
    });
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
});

// HTML Dashboard
usageRouter.get('/usage', (req, res) => {
  try {
    const stats = usageTracker.getUsageStats();
    
    const html = generateDashboard(stats);
    res.send(html);
  } catch (error: any) {
    res.status(500).send(`<h1>Error loading usage data</h1><p>${error.message}</p>`);
  }
});

// Reset usage (admin only - add authentication in production!)
usageRouter.post('/usage/reset', (req, res) => {
  try {
    const { service } = req.body;
    if (service === 'all') {
      usageTracker.resetAll();
      res.json({ success: true, message: 'Reset all usage counters' });
    } else if (service) {
      usageTracker.resetService(service);
      res.json({ success: true, message: `Reset ${service} counter` });
    } else {
      res.status(400).json({ error: 'Specify service or "all"' });
    }
  } catch (error: any) {
    res.status(500).json({ error: error.message });
  }
});

function generateDashboard(stats: any): string {
  return `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>API Usage Dashboard - ListLift AI</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
      background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
      min-height: 100vh;
      padding: 20px;
    }
    .container { max-width: 1200px; margin: 0 auto; }
    .header {
      background: white;
      border-radius: 16px;
      padding: 32px;
      margin-bottom: 24px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.1);
    }
    .header h1 { font-size: 32px; color: #1a202c; margin-bottom: 8px; }
    .header .subtitle { color: #718096; font-size: 16px; }
    .meta-info {
      display: flex;
      gap: 24px;
      margin-top: 16px;
      padding-top: 16px;
      border-top: 1px solid #e2e8f0;
      flex-wrap: wrap;
    }
    .meta-item {
      display: flex;
      align-items: center;
      gap: 8px;
      color: #4a5568;
      font-size: 14px;
    }
    .services-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
      gap: 24px;
      margin-bottom: 24px;
    }
    .service-card {
      background: white;
      border-radius: 16px;
      padding: 24px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.1);
      transition: transform 0.2s, box-shadow 0.2s;
    }
    .service-card:hover {
      transform: translateY(-4px);
      box-shadow: 0 20px 60px rgba(0,0,0,0.15);
    }
    .service-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 16px;
    }
    .service-name {
      font-size: 18px;
      font-weight: 600;
      color: #1a202c;
      text-transform: capitalize;
    }
    .service-status { font-size: 24px; }
    .usage-bar-container {
      background: #f7fafc;
      border-radius: 8px;
      height: 32px;
      overflow: hidden;
      margin-bottom: 12px;
      position: relative;
    }
    .usage-bar {
      height: 100%;
      transition: width 0.3s ease;
      display: flex;
      align-items: center;
      justify-content: center;
      color: white;
      font-weight: 600;
      font-size: 14px;
    }
    .usage-bar.ok { background: linear-gradient(90deg, #48bb78, #38a169); }
    .usage-bar.caution { background: linear-gradient(90deg, #ed8936, #dd6b20); }
    .usage-bar.warning { background: linear-gradient(90deg, #f6ad55, #ed8936); }
    .usage-bar.critical { background: linear-gradient(90deg, #fc8181, #f56565); }
    .usage-details {
      display: grid;
      grid-template-columns: repeat(2, 1fr);
      gap: 12px;
      margin-top: 16px;
    }
    .detail-item {
      display: flex;
      justify-content: space-between;
      font-size: 14px;
      color: #4a5568;
    }
    .detail-label { font-weight: 500; }
    .detail-value { font-weight: 600; color: #2d3748; }
    .alert-box {
      background: white;
      border-radius: 16px;
      padding: 24px;
      margin-bottom: 24px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.1);
      border-left: 4px solid #f56565;
    }
    .alert-box.warning { border-left-color: #ed8936; }
    .alert-box.info { border-left-color: #4299e1; }
    .alert-title {
      font-size: 18px;
      font-weight: 600;
      margin-bottom: 8px;
      color: #1a202c;
    }
    .alert-content { color: #4a5568; line-height: 1.6; }
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
      gap: 16px;
      background: white;
      border-radius: 16px;
      padding: 24px;
      box-shadow: 0 10px 40px rgba(0,0,0,0.1);
    }
    .stat-box {
      text-align: center;
      padding: 16px;
      background: #f7fafc;
      border-radius: 12px;
    }
    .stat-value {
      font-size: 32px;
      font-weight: 700;
      color: #2d3748;
      margin-bottom: 4px;
    }
    .stat-label {
      font-size: 14px;
      color: #718096;
      text-transform: uppercase;
      letter-spacing: 0.5px;
    }
    .refresh-button {
      position: fixed;
      bottom: 24px;
      right: 24px;
      background: white;
      color: #667eea;
      border: none;
      border-radius: 50%;
      width: 56px;
      height: 56px;
      font-size: 24px;
      cursor: pointer;
      box-shadow: 0 10px 40px rgba(0,0,0,0.2);
      transition: transform 0.2s, box-shadow 0.2s;
    }
    .refresh-button:hover {
      transform: scale(1.1);
      box-shadow: 0 15px 50px rgba(0,0,0,0.3);
    }
    .refresh-button:active { transform: scale(0.95); }
    @keyframes pulse {
      0%, 100% { opacity: 1; }
      50% { opacity: 0.5; }
    }
    .critical-alert { animation: pulse 2s infinite; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🛡️ API Usage Dashboard</h1>
      <p class="subtitle">Monitor your API usage to avoid unexpected charges</p>
      <div class="meta-info">
        <div class="meta-item">
          <span>📅 Current Month:</span>
          <strong>${stats.current_month}</strong>
        </div>
        <div class="meta-item">
          <span>🔄 Last Reset:</span>
          <strong>${new Date(stats.last_reset).toLocaleDateString()}</strong>
        </div>
        <div class="meta-item">
          <span>⏰ Auto-Reset:</span>
          <strong>1st of each month</strong>
        </div>
      </div>
    </div>
    
    ${generateAlerts(stats)}
    
    <div class="services-grid">
      ${Object.entries(stats.services).map(([service, data]: [string, any]) => generateServiceCard(service, data)).join('')}
    </div>
    
    <div class="stats-grid">
      <div class="stat-box">
        <div class="stat-value">${calculateTotalUsage(stats)}%</div>
        <div class="stat-label">Avg Usage</div>
      </div>
      <div class="stat-box">
        <div class="stat-value">${countCriticalServices(stats)}</div>
        <div class="stat-label">Critical Services</div>
      </div>
      <div class="stat-box">
        <div class="stat-value">${countWarningServices(stats)}</div>
        <div class="stat-label">Warning Services</div>
      </div>
      <div class="stat-box">
        <div class="stat-value">$${estimatedCost(stats)}</div>
        <div class="stat-label">Est. Cost</div>
      </div>
    </div>
  </div>
  
  <button class="refresh-button" onclick="location.reload()" title="Refresh Dashboard">
    🔄
  </button>
  
  <script>
    setTimeout(() => location.reload(), 30000);
  </script>
</body>
</html>
  `;
}

function generateServiceCard(service: string, data: any): string {
  const percentage = parseFloat(data.percentage);
  let barClass = 'ok';
  if (percentage >= 95) barClass = 'critical';
  else if (percentage >= 90) barClass = 'warning';
  else if (percentage >= 80) barClass = 'caution';
  
  const statusIcon = data.status.split(' ')[0];
  
  return `
    <div class="service-card ${percentage >= 95 ? 'critical-alert' : ''}">
      <div class="service-header">
        <div class="service-name">${service.replace(/_/g, ' ')}</div>
        <div class="service-status">${statusIcon}</div>
      </div>
      
      <div class="usage-bar-container">
        <div class="usage-bar ${barClass}" style="width: ${Math.min(percentage, 100)}%">
          ${percentage.toFixed(1)}%
        </div>
      </div>
      
      <div class="usage-details">
        <div class="detail-item">
          <span class="detail-label">Current:</span>
          <span class="detail-value">${data.current.toLocaleString()}</span>
        </div>
        <div class="detail-item">
          <span class="detail-label">Limit:</span>
          <span class="detail-value">${data.limit === 0 ? 'Paid' : data.limit.toLocaleString()}</span>
        </div>
        <div class="detail-item">
          <span class="detail-label">Safe Limit:</span>
          <span class="detail-value">${data.safe_limit.toLocaleString()}</span>
        </div>
        <div class="detail-item">
          <span class="detail-label">Remaining:</span>
          <span class="detail-value">${data.limit > 0 ? (data.limit - data.current).toLocaleString() : 'N/A'}</span>
        </div>
      </div>
    </div>
  `;
}

function generateAlerts(stats: any): string {
  const criticalServices = Object.entries(stats.services)
    .filter(([_, data]: [string, any]) => parseFloat(data.percentage) >= 95);
  
  const warningServices = Object.entries(stats.services)
    .filter(([_, data]: [string, any]) => parseFloat(data.percentage) >= 90 && parseFloat(data.percentage) < 95);
  
  let alerts = '';
  
  if (criticalServices.length > 0) {
    alerts += `
      <div class="alert-box critical-alert">
        <div class="alert-title">🚨 CRITICAL: API Limits Almost Reached!</div>
        <div class="alert-content">
          The following services are at 95%+ usage and will be blocked:
          <strong>${criticalServices.map(([name]) => name.replace(/_/g, ' ')).join(', ')}</strong>.
          All API calls for these services are now BLOCKED to prevent charges.
        </div>
      </div>
    `;
  }
  
  if (warningServices.length > 0) {
    alerts += `
      <div class="alert-box warning">
        <div class="alert-title">⚠️ WARNING: Approaching API Limits</div>
        <div class="alert-content">
          The following services are at 90%+ usage:
          <strong>${warningServices.map(([name]) => name.replace(/_/g, ' ')).join(', ')}</strong>.
          Consider reducing usage or they will be blocked at 95%.
        </div>
      </div>
    `;
  }
  
  if (criticalServices.length === 0 && warningServices.length === 0) {
    alerts += `
      <div class="alert-box info">
        <div class="alert-title">✅ All Systems Operating Normally</div>
        <div class="alert-content">
          All API services are within safe usage limits. Your free tier quotas will reset on the 1st of next month.
        </div>
      </div>
    `;
  }
  
  return alerts;
}

function calculateTotalUsage(stats: any): string {
  const services = Object.values(stats.services) as any[];
  const validServices = services.filter((s: any) => s.limit > 0);
  if (validServices.length === 0) return '0';
  
  const avgPercentage = validServices.reduce((sum: number, s: any) => sum + parseFloat(s.percentage), 0) / validServices.length;
  return avgPercentage.toFixed(1);
}

function countCriticalServices(stats: any): number {
  return Object.values(stats.services).filter((s: any) => parseFloat(s.percentage) >= 95).length;
}

function countWarningServices(stats: any): number {
  return Object.values(stats.services).filter((s: any) => {
    const pct = parseFloat(s.percentage);
    return pct >= 90 && pct < 95;
  }).length;
}

function estimatedCost(stats: any): string {
  const anthropicData = (stats.services as any).anthropic;
  if (!anthropicData) return '0.00';
  
  const cost = anthropicData.current * 0.015;
  return cost.toFixed(2);
}
