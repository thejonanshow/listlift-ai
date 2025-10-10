# Runloop Blueprints & Snapshots Optimization Strategy

## Current Problem: Slow & Expensive Setup

### Time Breakdown (Current Approach)
```
Per Agent:
├─ Devbox Provisioning:      ~15-30 seconds
├─ apt-get update + install:  ~2-3 minutes
├─ npm install globals:       ~1-2 minutes
├─ Git setup:                 ~5 seconds
├─ Claude API call:           ~3-5 minutes
├─ npm install (per pkg):     ~1-3 minutes
├─ TypeScript compilation:    ~30 seconds
└─ TOTAL PER AGENT:           ~8-15 minutes setup overhead

7 Agents × 10 min avg = ~70 minutes wasted on setup
```

### Cost Breakdown (Current)
```
Setup time costs:
- 70 minutes × $0.05/min (LARGE devbox) = ~$3.50 just for setup
- Actual work: ~$23 (Claude + compute)
- TOTAL: ~$26.50

Wasted: 13% of cost is just repeating the same setup!
```

---

## Solution: Blueprints + Snapshots

### What Are They?

**Blueprints**
- Pre-built Docker-like images with all dependencies
- Boots in <2 seconds vs 3-5 minutes
- Shared across all agents
- Created once, reused infinitely

**Snapshots**
- Saves complete devbox state (disk, files, installed packages)
- Can fork from snapshots to resume work
- Perfect for debugging or iterating

---

## Optimization Strategy

### Phase 1: Base Blueprint (One-Time Setup)

Create a blueprint with ALL common dependencies:

```dockerfile
# Conceptual - Runloop uses setup_commands
FROM ubuntu:22.04

# All system packages
RUN apt-get update && apt-get install -y \
    git \
    nodejs \
    npm \
    curl \
    jq \
    build-essential \
    python3 \
    python3-pip

# Global npm packages
RUN npm install -g \
    typescript \
    tsx \
    node-pg-migrate \
    ts-node

# Git config
RUN git config --global user.name 'ListLift Agent' && \
    git config --global user.email 'agent@listlift.ai'

# Pre-create workspace
RUN mkdir -p /workspace
WORKDIR /workspace
```

**API Call to Create Blueprint:**
```bash
curl -X POST 'https://api.runloop.ai/v1/blueprints' \
  -H "Authorization: Bearer $RUNLOOP_API_KEY" \
  -H 'Content-Type: application/json' \
  -d '{
    "name": "listlift-base-v1",
    "setup_commands": [
      "apt-get update -qq",
      "apt-get install -y -qq git nodejs npm curl jq build-essential python3",
      "npm install -g typescript tsx node-pg-migrate",
      "git config --global user.name '\''ListLift Agent'\''",
      "git config --global user.email '\''agent@listlift.ai'\''",
      "mkdir -p /workspace"
    ]
  }'
```

### Phase 2: Use Blueprint for All Agents

```bash
# Instead of:
curl -X POST "${API_BASE}/devboxes" \
  -d '{"name": "agent-1", "launch_parameters": {...}}'

# Do this:
curl -X POST "${API_BASE}/devboxes" \
  -d '{
    "name": "agent-1",
    "blueprint_id": "bpt_xyz123",  # <-- Use the blueprint!
    "launch_parameters": {...}
  }'
```

**New Time Per Agent:**
```
├─ Devbox from Blueprint:  ~2 seconds  (was 3-5 min!)
├─ Claude API call:        ~3-5 minutes
├─ npm install:            ~1-3 minutes
├─ TypeScript compile:     ~30 seconds
└─ TOTAL:                  ~5-9 minutes (was 8-15 min!)

Savings: 3-6 minutes per agent × 7 = 21-42 minutes total!
```

### Phase 3: Agent-Specific Snapshots (Optional)

After Agent 1 completes, snapshot it:

```bash
curl -X POST "${API_BASE}/devboxes/${devbox_id}/snapshot_disk" \
  -H "Authorization: Bearer $RUNLOOP_API_KEY" \
  -d '{
    "name": "agent-1-complete"
  }'
```

**Use Cases:**
- **Debugging**: Restore exact state when agent failed
- **Iteration**: Fork from snapshot to try different approaches
- **Testing**: Clone snapshot to test different prompts

---

## Implementation Plan

### Step 1: Create Base Blueprint (One-Time)

```bash
#!/bin/bash
# create-blueprint.sh

RUNLOOP_API_KEY="ak_31CVQbjyf6AUt182lOKjg"

echo "Creating ListLift base blueprint..."

response=$(curl -s -X POST "https://api.runloop.ai/v1/blueprints" \
  -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "listlift-base-v1",
    "setup_commands": [
      "apt-get update -qq",
      "DEBIAN_FRONTEND=noninteractive apt-get install -y -qq git nodejs npm curl jq build-essential python3 ca-certificates",
      "npm install -g typescript@latest tsx@latest node-pg-migrate@latest",
      "git config --global user.name \"ListLift Agent\"",
      "git config --global user.email \"agent@listlift.ai\"",
      "mkdir -p /workspace"
    ]
  }')

blueprint_id=$(echo "$response" | jq -r '.id')

echo "Blueprint created: ${blueprint_id}"
echo "Save this ID to .env:"
echo "LISTLIFT_BLUEPRINT_ID=${blueprint_id}"
```

### Step 2: Modify start-agents.sh

```bash
# In create_or_get_devbox function, change from:
response=$(curl -s -X POST "${API_BASE}/devboxes" \
    -d "{
        \"name\": \"${name}\",
        \"launch_parameters\": {...}
    }")

# To:
response=$(curl -s -X POST "${API_BASE}/devboxes" \
    -d "{
        \"name\": \"${name}\",
        \"blueprint_id\": \"${LISTLIFT_BLUEPRINT_ID}\",  # <-- Add this!
        \"launch_parameters\": {...}
    }")
```

### Step 3: Remove Redundant Setup

```bash
# DELETE these lines (already in blueprint):
exec_cmd "$devbox_id" "apt-get update -qq && apt-get install..."
exec_cmd "$devbox_id" "npm install -g typescript tsx node-pg-migrate"
exec_cmd "$devbox_id" "git config --global..."

# Keep only agent-specific work:
exec_cmd "$devbox_id" "git init /workspace"
# ... send to Claude
# ... npm install for generated packages
```

---

## Cost-Benefit Analysis

### Before Optimization
```
Setup overhead:     70 minutes × $0.05/min = $3.50
Actual work:        ~$23.00
TOTAL:              ~$26.50
Total time:         ~4 hours
```

### After Blueprint Optimization
```
Blueprint creation: One-time ~5 min × $0.05 = $0.25
Setup overhead:     14 minutes (2min × 7) × $0.05 = $0.70
Actual work:        ~$23.00
TOTAL:              ~$23.95

Savings:            $2.55 per run (10% cost reduction)
Time saved:         ~56 minutes per run (23% faster)
```

### After 10 Runs
```
Without blueprints: 10 × $26.50 = $265.00
With blueprints:    $0.25 + (10 × $23.95) = $239.75

Total savings:      $25.25 (10%)
Total time saved:   ~9.3 hours
```

---

## Advanced: Snapshot Strategy

### When to Snapshot

1. **After Agent 1 (Database)**
   - Most dependencies installed
   - Can fork for testing schema changes

2. **After All Backend Agents**
   - Complete backend ready
   - Can iterate on frontend without rebuilding backend

3. **Before Expensive Operations**
   - Before long npm installs
   - Before complex compilations

### Snapshot Workflow

```bash
# After Agent 1 completes successfully:
snapshot_id=$(curl -s -X POST \
  "${API_BASE}/devboxes/${devbox_id}/snapshot_disk" \
  -H "Authorization: Bearer ${RUNLOOP_API_KEY}" \
  -d '{"name": "agent-1-complete"}' | jq -r '.id')

# Later, create new devbox from snapshot:
curl -X POST "${API_BASE}/devboxes" \
  -d "{
    \"name\": \"test-agent-1-variation\",
    \"snapshot_id\": \"${snapshot_id}\"
  }"
```

---

## Recommended Next Steps

1. **✅ Create Base Blueprint** (5 minutes, one-time)
   ```bash
   ./create-blueprint.sh
   ```

2. **✅ Update .env with Blueprint ID**
   ```bash
   echo "LISTLIFT_BLUEPRINT_ID=bpt_xyz123" >> .env
   ```

3. **✅ Modify start-agents.sh** to use blueprint

4. **✅ Test with One Agent** to verify speedup

5. **✅ Run Full Build** - should be ~25% faster

6. **Consider** adding snapshots for iteration/debugging

---

## Blueprint Versioning Strategy

```
listlift-base-v1:     Initial setup (current)
listlift-base-v2:     + Common npm packages (lodash, express)
listlift-base-v3:     + TypeScript configs
listlift-agent-1-v1:  Agent 1 complete (snapshot)
listlift-backend-v1:  All backend complete (snapshot)
```

---

## Monitoring Blueprint Usage

```bash
# List blueprints
curl -s -X GET "https://api.runloop.ai/v1/blueprints" \
  -H "Authorization: Bearer $RUNLOOP_API_KEY" | jq '.'

# Get blueprint build logs
curl -s -X GET "https://api.runloop.ai/v1/blueprints/${blueprint_id}/logs" \
  -H "Authorization: Bearer $RUNLOOP_API_KEY"

# List snapshots
curl -s -X GET "https://api.runloop.ai/v1/devboxes/${devbox_id}/snapshots" \
  -H "Authorization: Bearer $RUNLOOP_API_KEY"
```

---

## Summary

**Immediate Win: Base Blueprint**
- Creates once: ~5 minutes + $0.25
- Saves per run: ~56 minutes + $2.55
- ROI: Pays for itself on first run!

**Future Win: Snapshots**
- Enable rapid iteration
- Debug failed agents
- Test variations quickly

**Total Impact**
- ⚡ 23% faster builds
- 💰 10% cost reduction
- 🔄 Infinite reusability
- 🐛 Better debugging workflow

---

**Ready to implement? Run:**
```bash
./create-blueprint.sh
# Save the blueprint ID, update start-agents.sh, profit!
```
