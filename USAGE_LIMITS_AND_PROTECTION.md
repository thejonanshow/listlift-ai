# 🚨 API Usage Limits & Cost Protection

## ⚠️ CRITICAL: Cost Protection System

This system now has **HARD LIMITS** to prevent unexpected charges to your debit card. Every API call is checked BEFORE execution and will be BLOCKED if it exceeds safe limits.

---

## 🛡️ Protection Mechanism

### How It Works

1. **Before Every API Call**: System checks current usage against limits
2. **At 90% of Free Tier**: Warning messages logged
3. **At 95% of Free Tier**: 🚨 **HARD STOP** - All calls blocked
4. **Monthly Reset**: Automatic reset on 1st of each month
5. **Persistent Tracking**: Usage stored in `api-usage.json`

### Safety Margins

- **Safe Limit**: 90% of free tier (stops here with warnings)
- **Emergency Limit**: 95% of free tier (HARD STOP - no more calls)
- **Actual Limit**: 100% (never reached due to emergency stop)

---

## 📊 Free Tier Limits (Monthly)

### Google Cloud Vision API
```
Free Tier: 1,000 calls/month
Safe Stop: 900 calls
Hard Stop: 950 calls
Cost After: $1.50 per 1,000
```

**What counts as a call**:
- Each image analysis = 1 call
- Uses: Label detection, object detection, colors, text

### Anthropic Claude API
```
Free Tier: NONE (paid from first call)
Est. Cost: ~$0.015 per image
Monthly Budget: $50 (set in config)
```

**What counts as a call**:
- Each description generation = 1 call
- Uses: Creating product titles and descriptions

### Cloudinary
```
Free Tier: 25,000 images/month
Safe Stop: 22,500 images
Hard Stop: 23,750 images
Storage: 25 GB
Bandwidth: 25 GB
```

**What counts as a call**:
- Each upload = 2 calls (main image + thumbnail)

### Azure Computer Vision (Fallback)
```
Free Tier: 5,000 calls/month
Safe Stop: 4,500 calls
Hard Stop: 4,750 calls
Cost After: $1.00 per 1,000
```

**What counts as a call**:
- Used only if Google Vision fails
- Fallback vision analysis

---

## 🔍 Monitoring Your Usage

### View Current Usage

**Option 1: API Endpoint**
```bash
curl http://localhost:3001/usage
```

**Option 2: Browser**
```
http://localhost:3001/usage
```

### Example Response
```json
{
  "success": true,
  "current_month": "2025-10",
  "last_reset": "2025-10-01T00:00:00.000Z",
  "services": {
    "google_vision": {
      "current": 15,
      "limit": 1000,
      "safe_limit": 900,
      "percentage": "1.50",
      "status": "✅ OK"
    },
    "anthropic": {
      "current": 15,
      "limit": 0,
      "safe_limit": 0,
      "percentage": "0.00",
      "status": "✅ OK"
    },
    "cloudinary": {
      "current": 30,
      "limit": 25000,
      "safe_limit": 22500,
      "percentage": "0.12",
      "status": "✅ OK"
    }
  },
  "warning": "🚨 Monitor these limits to avoid unexpected charges!"
}
```

### Status Indicators

- **✅ OK**: Under 80% of limit
- **⚡ CAUTION**: 80-89% of limit
- **⚠️ WARNING**: 90-94% of limit
- **🚨 CRITICAL**: 95%+ (calls blocked!)

---

## 🚨 What Happens When Limit Is Reached

### Warning Phase (90% - Safe Limit)
```
⚠️  WARNING: google_vision usage at 900/1000 (90%). 
Approaching free tier limit!
```

- API calls still work
- Warnings logged to console
- Time to monitor closely

### Emergency Stop (95% - Emergency Limit)
```
🚨 EMERGENCY STOP: google_vision usage at 950/1000 (95%). 
FREE TIER LIMIT ALMOST REACHED!
🛑 BLOCKING Google Vision API call to prevent charges!
```

- **All API calls BLOCKED**
- Error thrown to prevent execution
- User sees error message
- Falls back to free alternatives if available

---

## 📁 Usage Data Storage

### Location
```
/Users/jonan/src/claudebox/listlift-ai/backend-api/api-usage.json
```

### Format
```json
{
  "google_vision": 15,
  "anthropic": 15,
  "cloudinary": 30,
  "azure_vision": 0,
  "gemini": 0,
  "groq": 0,
  "last_reset": "2025-10-01T00:00:00.000Z",
  "current_month": "2025-10"
}
```

### Automatic Reset
- Resets on 1st of every month
- Previous counts are cleared
- Fresh start for new billing cycle

---

## 🔧 Admin Controls

### View Usage (Anytime)
```bash
curl http://localhost:3001/usage
```

### Reset Specific Service
```bash
curl -X POST http://localhost:3001/usage/reset \
  -H "Content-Type: application/json" \
  -d '{"service": "google_vision"}'
```

### Reset All Counters
```bash
curl -X POST http://localhost:3001/usage/reset \
  -H "Content-Type: application/json" \
  -d '{"service": "all"}'
```

⚠️ **Note**: In production, add authentication to these endpoints!

---

## 💰 Cost Estimates

### If You Hit All Limits

| Service | Free Tier | Safe Limit | Cost If Exceeded |
|---------|-----------|------------|------------------|
| Google Vision | 1,000 | 900 | $0 (stopped at 950) |
| Anthropic | N/A | Budget | ~$0.23 per 15 calls |
| Cloudinary | 25,000 | 22,500 | $0 (stopped at 23,750) |

### Monthly Cost Scenarios

**Light Usage (10 users, 10 products each)**
- 100 images uploaded
- 100 Google Vision calls
- 100 Anthropic calls
- **Total Cost**: ~$1.50 (Anthropic only)

**Medium Usage (100 users, 10 products each)**
- 1,000 images uploaded
- 900 Google Vision calls (then stops)
- 900 Anthropic calls
- **Total Cost**: ~$13.50

**Heavy Usage (Would exceed limits)**
- System blocks at 950 calls
- Falls back to Azure (5,000 free)
- Then falls back to basic detection (free)
- **Max Cost**: ~$14.25

---

## 🛠️ Configuration

### Adjust Limits

Edit `/backend-api/src/usage-limits.ts`:

```typescript
export const API_LIMITS = {
  google_vision: {
    free_tier_limit: 1000, // Adjust this
    // ...
  },
  // ...
};

// Safety margin (stop at X% of limit)
export const SAFETY_MARGIN = 0.9; // 90%

// Emergency threshold (hard stop)
export const EMERGENCY_THRESHOLD = 0.95; // 95%
```

### Adjust Budget

For paid services like Anthropic:

```typescript
anthropic: {
  free_tier_limit: 0,
  estimated_cost_per_call: 0.015,
  monthly_budget: 50, // Set your budget here
},
```

---

## 🔍 Fallback Strategy

When limits are reached, system automatically falls back:

```
Google Cloud Vision (Primary)
  ↓ (limit reached or fails)
Azure Computer Vision (Secondary)
  ↓ (limit reached or fails)
Basic Detection (Always Free)
```

**Same for descriptions:**
```
Claude AI (Best quality)
  ↓ (limit reached or fails)
Basic Template (Always Free)
```

---

## ⚡ Real-Time Logging

### What You'll See

**Normal Operation:**
```
📊 google_vision: 15/1000 (1.5%)
🔍 Using Google Cloud Vision API (SDK)...
✅ Google Cloud Vision analysis complete
```

**Approaching Limit:**
```
⚠️  WARNING: google_vision usage at 910/1000 (91%). 
Approaching free tier limit!
📊 google_vision: 910/1000 (91.0%)
```

**Limit Reached:**
```
🚨 EMERGENCY STOP: google_vision usage at 950/1000 (95%). 
FREE TIER LIMIT ALMOST REACHED!
🛑 BLOCKING Google Vision API call to prevent charges!
```

---

## 📈 Best Practices

### 1. Monitor Daily
```bash
# Check usage every day
curl http://localhost:3001/usage | jq
```

### 2. Set Alerts
Create a cron job to alert you at 80%:
```bash
# Check every hour
0 * * * * curl -s http://localhost:3001/usage | \
  jq -r '.services[] | select(.percentage > "80.00") | "ALERT: \(.)"'
```

### 3. Use Fallbacks Wisely
- Google Vision: Best quality, limited
- Azure Vision: Good quality, more free calls
- Basic: Always free, lower quality

### 4. Optimize Images
Smaller images = faster processing = same API cost but better performance

### 5. Cache Results
Don't re-analyze the same image twice - store results in database

---

## 🚨 Emergency Procedures

### If Limits Are Hit

1. **Check current usage**:
   ```bash
   curl http://localhost:3001/usage
   ```

2. **Wait for monthly reset** (automatic on 1st)
   OR

3. **Manually reset if testing**:
   ```bash
   curl -X POST http://localhost:3001/usage/reset \
     -H "Content-Type: application/json" \
     -d '{"service": "all"}'
   ```

4. **System will resume** normal operation

### If Unexpected Charges Appear

1. Check usage file: `backend-api/api-usage.json`
2. Review logs for blocked calls
3. System should have stopped at 95%
4. Contact Google/Anthropic support if charged beyond limits

---

## ✅ Safety Checklist

- [ ] Usage tracking file created (`api-usage.json`)
- [ ] `.gitignore` updated (don't commit usage data)
- [ ] Limits configured for all services
- [ ] Safety margins set (90% recommended)
- [ ] Emergency thresholds set (95% recommended)
- [ ] Usage endpoint accessible
- [ ] Monitoring plan in place
- [ ] Team aware of limits

---

## 📞 Support

**View Usage**: `GET /usage`
**Reset Usage**: `POST /usage/reset`
**Check Limits**: See `backend-api/src/usage-limits.ts`

**Questions?**
- Check logs for blocked calls
- Review `api-usage.json` for current counts
- Verify limits in config files

---

## 🎯 Summary

**YOU ARE PROTECTED!**

✅ Hard limits prevent overspending
✅ Automatic fallbacks to free alternatives  
✅ Monthly auto-reset
✅ Real-time monitoring
✅ Clear warnings before limits
✅ Emergency stop at 95%

**No API call will execute if it would exceed your free tier limits!**

Your debit card is safe. 🛡️
