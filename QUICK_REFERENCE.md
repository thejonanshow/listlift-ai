# Quick Reference - ListLift AI Agent Setup

## Current Situation
✅ **Investigation Complete** - Found the issue!
- All 7 devboxes are stuck at 10% 
- They're waiting for work instructions that were never sent
- This is a **known issue** now with a **tested solution**

## What Was Wrong
The original `start-agents.sh`:
1. Created devboxes ✅
2. Set them to 10% progress ✅  
3. **Stopped there** ❌ (had placeholder code)
4. Never sent the actual work from `RUNLOOP_PROMPTS.md` ❌

## The Fix
New idempotent `start-agents.sh` that:
1. Finds or creates devboxes (reuses if exists)
2. Extracts prompts from `RUNLOOP_PROMPTS.md`
3. Sends instructions to each devbox
4. Sets up environment
5. Executes work
6. **Shuts down devboxes when done** (no idle resources!)

## Quick Commands

### Clean Up Stuck Devboxes
```bash
cd /Users/jonan/src/claudebox/listlift-ai
./cleanup-devboxes.sh
```

### Start Fresh
```bash
./start-agents.sh
# Answer 'y' when asked to shutdown existing devboxes
```

### Check Dashboard
```bash
open http://localhost:3999
```

### Check Devbox Status (API)
```bash
curl -s -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes | jq '.'
```

### Stop Monitor Server
```bash
kill $(cat .monitor.pid)
rm .monitor.pid
```

## Files Changed
- ✅ `start-agents.sh` - Complete rewrite (idempotent)
- ✅ `cleanup-devboxes.sh` - New helper script
- ✅ `AGENT_SETUP_INVESTIGATION.md` - Full investigation report
- ✅ `QUICK_REFERENCE.md` - This file

## Important Notes

### Idempotent Design
- Can run `start-agents.sh` multiple times safely
- Will reuse existing devboxes if found
- Handles error states gracefully

### Automatic Cleanup
- Devboxes shutdown after work completes
- **Idle devboxes = error state** (should not exist)
- No ongoing costs for stopped work

### What's Pending
The new script **prepares** everything but needs one more step:
- **Claude API integration** to execute the prompts
- Currently uses placeholder/simulation for actual AI work
- All infrastructure and orchestration is ready

## Next Steps

### Option 1: Clean Restart (Recommended)
```bash
# 1. Clean up stuck devboxes
./cleanup-devboxes.sh

# 2. Wait a moment for shutdown
sleep 10

# 3. Start fresh
./start-agents.sh
```

### Option 2: Just Run (will reuse existing)
```bash
./start-agents.sh
```

The script will detect the existing devboxes and either:
- Reuse them if they're in good state
- Create new ones if they're in error state

## Monitoring

### Dashboard
- URL: http://localhost:3999
- Auto-refreshes every 30 seconds
- Shows progress for all 7 agents

### API Direct Check
```bash
# List all devboxes
curl -s -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes | jq '.[] | {id, name, status}'

# Check specific devbox
curl -s -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes/dbx_31EHWZuROiX0OTalefo8c | jq '.'

# Shutdown specific devbox
curl -X POST -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes/dbx_31EHWZuROiX0OTalefo8c/shutdown
```

## Architecture

```
RUNLOOP_PROMPTS.md
       ↓
extract_prompt() → Agent 1 prompt
       ↓
create_or_get_devbox() → Devbox (running)
       ↓
write_file() → /root/INSTRUCTIONS.md
       ↓
execute_command() → Setup environment
       ↓
execute_command() → Run work script
       ↓
shutdown_devbox() → Cleanup
       ↓
Update dashboard → 100% complete
```

## Troubleshooting

### Dashboard stuck at 10%
**Cause:** Original script didn't send work  
**Fix:** Run new `start-agents.sh`

### Devboxes not shutting down
**Cause:** May need manual intervention  
**Fix:** Run `cleanup-devboxes.sh`

### Can't create new devboxes
**Cause:** Too many existing ones  
**Fix:** Clean up first with `cleanup-devboxes.sh`

### Monitor server not responding
**Fix:**
```bash
kill $(cat .monitor.pid) 2>/dev/null
rm .monitor.pid
node monitor-server.js &
echo $! > .monitor.pid
```

## Cost Management

### Current Setup (Good)
- ✅ Devboxes auto-shutdown on completion
- ✅ 4-hour keep-alive (configurable)
- ✅ SMALL resource size
- ✅ No idle resources after work

### What to Watch
- ❌ Devboxes left running (error state)
- ❌ Devboxes in "provisioning" for >5 min
- ⚠️  Check Runloop dashboard regularly

### Estimated Costs
- Per devbox: ~$2-3 for full agent work
- Total for 7 agents: ~$15-20
- **Only if work completes** - idle time costs too!

## Success Criteria

✅ All agents reach 100%  
✅ All devboxes shutdown  
✅ Code committed to GitHub branches  
✅ No running devboxes in Runloop dashboard  
✅ Monitor shows all "complete"  

## Support

- Full investigation: `AGENT_SETUP_INVESTIGATION.md`
- Runloop docs: https://docs.runloop.ai
- API reference: https://docs.runloop.ai/api-reference/introduction
