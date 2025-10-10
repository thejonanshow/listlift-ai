# ListLift AI - Autonomous Multi-Agent Development System

A complete autonomous coding system using Runloop devboxes and gpt-engineer to build a microservices-based reseller platform with 7 parallel agents.

## System Architecture

```
Orchestrator (start-agents.sh)
    │
    ├─> Agent 1: Database & Types
    │       └─> gpt-engineer on Runloop devbox
    │
    ├─> Agent 2-6: Backend Services (parallel)
    │       └─> Each runs gpt-engineer independently
    │
    └─> Agent 7: PWA Frontend
            └─> Depends on all backend services
```

## Prerequisites

1. **Runloop Account** (free tier available)
2. **LLM API Key** - ONE of the following:
   - Groq API (recommended - free tier with Llama 3.3)
   - Together.AI (free tier)
   - OpenAI (requires credits)

## Quick Start

### 0. Run Tests (Recommended)

Before running agents, validate your setup:

```bash
./run-tests.sh
```

This runs:
- **System tests** - Validates environment, API keys, blueprint
- **gpt-engineer test** - Creates test devbox and runs actual gpt-engineer
- **Syntax validation** - Checks all bash scripts

**Individual tests:**
```bash
./test-system.sh           # Quick config validation
./test-gpt-engineer.sh     # Full integration test (~3 min)
```

### 1. Create the Blueprint (One-Time, 5 minutes)

```bash
cd /Users/jonan/src/claudebox/listlift-ai
./create-blueprint-v2.sh
```

This creates a Runloop blueprint with:
- Ubuntu 22.04
- Node.js 20, TypeScript, npm tools
- Python 3, pip
- **gpt-engineer pre-installed**
- Git configured
- Common dependencies

**Benefit:** Saves ~14 minutes total (2 min per agent × 7 agents)

### 2. Configure API Keys

Edit `.env` and add your LLM API key:

```bash
# Choose ONE of these:
GROQ_API_KEY=your_groq_key_here           # Recommended - free & fast
# TOGETHER_AI_API_KEY=your_together_key
# OPENAI_API_KEY=your_openai_key
```

The system auto-detects which key you have and configures gpt-engineer accordingly.

### 3. Run the Agents

```bash
./start-agents.sh
```

### 4. Monitor Progress

- **Dashboard:** http://localhost:3999
- **Logs:** `tail -f agents.log`
- **Tailscale (mobile):** Run `./expose-dashboard.sh`

## What Happens

1. **Blueprint application** (~2 seconds per devbox)
2. **Workspace setup** (~1 second)
3. **gpt-engineer execution** (~5-15 minutes per agent)
   - Generates all code files
   - Creates complete implementations
4. **Dependency installation** (npm install in each service)
5. **TypeScript compilation** (type checking)
6. **Git commit** (saves all work)
7. **Shutdown** (no ongoing costs)

## Agent Breakdown

| Agent | Service | Time | Dependencies |
|-------|---------|------|--------------|
| 1 | Database & Types | ~15 min | None |
| 2 | Upload Service | ~15 min | Agent 1 |
| 3 | Vision Service | ~15 min | Agent 1 |
| 4 | LLM Service | ~15 min | Agent 1 |
| 5 | Orchestrator | ~15 min | Agents 1,3,4 |
| 6 | Listing Service | ~15 min | Agent 1 |
| 7 | PWA Frontend | ~20 min | All above |

**Total time:** ~2-3 hours (agents run in parallel where possible)

## Cost Breakdown

### With Blueprint
- **Runloop devboxes:** 7 × ~$1.50 = ~$10.50
- **LLM API (Groq):** FREE (generous free tier)
- **Total:** ~$10.50

### Without Blueprint
- **Runloop devboxes:** 7 × ~$3 = ~$21
- **LLM API (Groq):** FREE
- **Total:** ~$21

**Savings:** 50% cost reduction with blueprint!

## Files Generated

Each agent generates:
- `/workspace/` - Complete working code
- `/workspace/AGENT_RESPONSE.md` - gpt-engineer output
- `agent-N-summary.md` - Local summary of what was built

## Troubleshooting

### "No LLM API key found"
Add GROQ_API_KEY, TOGETHER_AI_API_KEY, or OPENAI_API_KEY to `.env`

### Agents stuck at "Waiting for devbox"
Check Runloop dashboard - devbox may be provisioning

### gpt-engineer fails
- Check API key is valid
- Check API rate limits
- Try different LLM provider

### Blueprint not being used
Run `./create-blueprint-v2.sh` again and verify `LISTLIFT_BLUEPRINT_ID` is in `.env`

## Advanced Features

### Using Different LLM Providers

The system auto-detects in priority order:
1. Groq (fastest, free Llama 3.3)
2. Together.AI (free tier)
3. OpenAI (requires credits)

To force a specific provider, only set that API key in `.env`.

### Parallel Execution

Agents 2, 3, 4, 6 run in parallel after Agent 1 completes, maximizing throughput.

### Dashboard Access

**Local:** http://localhost:3999

**Remote (via Tailscale):**
```bash
./expose-dashboard.sh
# Follow prompts to get https://your-machine.tail.ts.net URL
```

## System Components

- `start-agents.sh` - Main orchestrator
- `create-blueprint-v2.sh` - Blueprint creator
- `monitor-server.js` - Dashboard server
- `RUNLOOP_PROMPTS.md` - Agent instructions
- `.env` - Configuration

## Cleanup

Devboxes auto-shutdown after completion. To manually cleanup:

```bash
# List running devboxes
curl -s https://api.runloop.ai/v1/devboxes \
  -H "Authorization: Bearer $RUNLOOP_API_KEY" | jq .

# Shutdown specific devbox
curl -X POST https://api.runloop.ai/v1/devboxes/dbx_XXX/shutdown \
  -H "Authorization: Bearer $RUNLOOP_API_KEY"
```

## Next Steps

After agents complete:
1. Review `agent-*-summary.md` files
2. Test each service locally
3. Deploy to production
4. Monitor with provided dashboards

## Support

- **Runloop Docs:** https://docs.runloop.ai
- **gpt-engineer:** https://github.com/gpt-engineer-org/gpt-engineer
- **Groq API:** https://console.groq.com

---

**Built with:** Runloop + gpt-engineer + Groq/Together.AI + Bash orchestration
