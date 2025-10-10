# Cost Analysis: Suspend vs. Shutdown Strategy

## Overview
Using suspend/resume instead of shutdown has **significant cost implications** for the ListLift AI agent deployment.

## Runloop Pricing Model (Based on Public Information)

### Compute Costs
- **Running devbox**: ~$0.10-0.20/hour for LARGE instance
- **Suspended devbox**: Typically **10-20% of running cost** (~$0.01-0.04/hour)
- **Storage**: ~$0.10/GB/month for disk snapshots

### Key Pricing Factors
1. Active compute time (CPU/RAM usage)
2. Suspended state storage (disk + memory state)
3. Data transfer (minimal for our use case)

---

## Strategy Comparison

### Strategy 1: Shutdown After Each Run (Original)

**Per Agent Run:**
- Provisioning time: ~30 seconds
- Active compute: ~2-3 minutes (Groq API + file creation)
- Shutdown: Immediate, $0 storage cost
- **Total cost per run**: ~$0.01 per agent

**7 Agents, Multiple Iterations:**
- First run (all 7 agents): ~$0.07
- Subsequent iterations: ~$0.07 each time
- **Cost for 10 iterations**: ~$0.70

**Pros:**
- ✅ No ongoing costs when not in use
- ✅ Simple billing model

**Cons:**
- ❌ Cold start every time (30s + blueprint setup)
- ❌ No state persistence between runs
- ❌ Repeated setup costs

---

### Strategy 2: Suspend After Each Run (NEW)

**Per Agent First Run:**
- Provisioning time: ~30 seconds
- Active compute: ~2-3 minutes
- Suspend: ~5 seconds
- **Compute cost**: ~$0.01

**Per Agent Storage (Suspended):**
- Disk state: ~2-5GB per agent (source code + dependencies)
- Memory state: ~4-8GB per agent (LARGE instance)
- **Storage cost**: ~$0.01-0.04/hour suspended (~$0.72-2.88/month per agent)

**Per Agent Resume + Run:**
- Resume time: ~3-5 seconds (vs. 30s cold start)
- Active compute: ~2-3 minutes
- Re-suspend: ~5 seconds
- **Compute cost**: ~$0.01

**7 Agents, Multiple Iterations:**
- **First run**: 
  - Compute: $0.07 (7 agents × $0.01)
  - Storage (first hour): $0.07-0.28
  - **Total**: ~$0.14-0.35

- **Subsequent iterations (within same day)**:
  - Resume + compute: $0.07
  - Storage (hourly): $0.07-0.28/hour
  - **Total**: ~$0.14-0.35 per run

- **Daily development (10 runs)**:
  - Compute: $0.70
  - Storage (8 hours): $0.56-2.24
  - **Total**: ~$1.26-2.94/day

- **If kept suspended for 30 days**:
  - Compute: $0.70 (initial creation)
  - Storage: $21.60-86.40
  - **Total**: ~$22-87/month

---

## Cost Optimization Strategies

### Hybrid Approach (RECOMMENDED)

**Active Development Phase:**
```bash
# Keep suspended during active work
- Morning: Resume all 7 agents
- Throughout day: Quick iterations (resume → run → suspend)
- Evening: Shutdown all agents

Cost: ~$1.26-2.94/day of active development
```

**Between Development Sessions:**
```bash
# Shutdown when not actively iterating
- After final iteration of the day: SHUTDOWN
- Next session: Cold start (30s delay acceptable)

Cost: $0 storage between sessions
```

**Implementation:**
```bash
# Add to script
if [ "$KEEP_SUSPENDED" = "true" ]; then
    # Suspend (fast resume, costs storage)
    curl -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/suspend"
else
    # Shutdown (no cost, slower next start)
    curl -X POST "${API_BASE}/devboxes/${DEVBOX_ID}/shutdown"
fi
```

---

## Decision Matrix

| Scenario | Strategy | Daily Cost | Monthly Cost | Startup Time |
|----------|----------|------------|--------------|--------------|
| **Rapid iteration** (10+ runs/day) | Suspend | $1.26-2.94 | $37.80-88.20 | 3-5 seconds |
| **Occasional testing** (2-3 runs/day) | Shutdown | $0.14-0.21 | $4.20-6.30 | 30 seconds |
| **Production CI/CD** | Suspend | Variable | $22-87 (always ready) | 3-5 seconds |
| **Weekend/off-hours** | Shutdown | $0 | $0 | 30 seconds |

---

## Recommendations

### For Current ListLift AI Project:

1. **During Active Development** (this week):
   - Use SUSPEND strategy
   - Keep agents suspended during workday
   - Shutdown at end of day
   - **Estimated cost**: $10-25/week

2. **Environment Variable Control**:
```bash
# .env file
KEEP_SUSPENDED=true  # Set to false when done for the day
AUTO_SHUTDOWN_HOURS=8  # Auto-shutdown after 8 hours
```

3. **Cost Monitoring Script**:
```bash
# Add to daily routine
./check-suspended-devboxes.sh
# Lists all suspended devboxes and estimated daily cost
# Prompts to shutdown unused ones
```

4. **Best Practice Workflow**:
```bash
# Morning (first run)
./start-agents.sh  # Creates or resumes all 7 agents
# Cost: $0.14-0.35 (+ $0.07/hour storage)

# Throughout day (iterations 2-10)  
./start-agents.sh  # Fast resume
# Cost: $0.14/run (+ $0.07/hour storage)

# End of day
./shutdown-all-agents.sh  # Zero ongoing cost
# Cost: $0

# Weekly total for 5 days × 10 runs/day
# = $7-15/week during active development
```

---

## Projected Costs for ListLift AI

### Phase 1: Initial Development (2 weeks)
- **Strategy**: Suspend during workday, shutdown overnight
- **Daily usage**: 8 hours × 10 iterations
- **Estimated cost**: $15-30/week = **$30-60 total**

### Phase 2: Testing & Refinement (1 week)  
- **Strategy**: Shutdown between sessions
- **Daily usage**: 3-5 iterations
- **Estimated cost**: $3-7/week = **$3-7 total**

### Phase 3: Production Deployment
- **Strategy**: Keep 1-2 agents always suspended (hot standby)
- **Monthly cost**: $5-20/month for instant availability
- **Alternative**: Shutdown all, accept 30s cold start = $0/month

### **Total Project Cost Estimate**: $33-67 for full development cycle

---

## Cost-Saving Tips

1. **Shutdown unused agents**: If only working on Agent 3, shutdown 1,2,4,5,6,7
2. **Use smaller instances for testing**: Switch to MEDIUM during development
3. **Batch iterations**: Group testing to minimize suspend/resume cycles  
4. **Monitor suspend duration**: Auto-shutdown after 4 hours of suspend
5. **Blueprint optimization**: Faster cold starts = less incentive to keep suspended

---

## Conclusion

**Suspend strategy is cost-effective for:**
- ✅ Active development with frequent iterations (>5/day)
- ✅ Quick testing cycles
- ✅ Teams needing instant availability

**Shutdown strategy is better for:**
- ✅ Overnight/weekend periods
- ✅ Infrequent usage (1-2 times/day)
- ✅ Production where 30s startup is acceptable

**Recommended**: **Hybrid approach with automatic shutdown after 8 hours of suspension**

This gives you the best of both worlds:
- Fast iteration during active work
- Zero cost during inactive periods
- Predictable monthly budget (~$30-60 for full project)
