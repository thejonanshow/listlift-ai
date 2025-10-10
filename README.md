# ListLift AI - Complete Automated Build System

## 🎯 What This Does

This is a **fully automated build system** that uses Claude AI to build an entire production application through 7 specialized agents. No placeholders, no TODOs - everything is **production-ready code**.

### What Gets Built

1. **Agent 1** - Database schema + TypeScript types
2. **Agent 2** - Image upload service (Express, Sharp, Cloudinary)
3. **Agent 3** - Vision analysis API (Google/Azure/AWS Computer Vision)
4. **Agent 4** - LLM description generator (Gemini/Groq/Together AI)
5. **Agent 5** - Orchestrator service (Bull queues, Socket.io, Redis)
6. **Agent 6** - Listing service (eBay + Facebook Marketplace APIs)
7. **Agent 7** - PWA Frontend (Next.js 14, Tailwind, camera capture)

## 🚀 One-Command Setup

```bash
cd /Users/jonan/src/claudebox/listlift-ai
npm run setup
```

This will:
- ✅ Set up centralized environment management
- ✅ Prompt for all required API keys with dashboard links
- ✅ Configure database, storage, and AI services
- ✅ Generate secure secrets automatically
- ✅ Validate all configurations
- ✅ Open relevant dashboards automatically

Then start development:
```bash
npm run dev
```

Or build the complete system:
```bash
export ANTHROPIC_API_KEY='sk-ant-your-key-here'
./run.sh
```

The build system will:
- ✅ Check prerequisites
- ✅ Create 7 isolated Runloop devboxes
- ✅ Send work instructions to Claude AI
- ✅ Build complete production code
- ✅ Compile and validate everything
- ✅ Shut down devboxes automatically
- ✅ Generate summary reports

## 🔧 Environment Management

The system uses **centralized environment management** to prevent magic strings from spreading throughout the codebase:

- **Single source of truth**: All environment variables in one `.env` file
- **Interactive setup**: Guided prompts with dashboard links for API keys
- **Validation**: Services validate required variables before startup
- **Multi-environment**: Support for development, staging, and production
- **Security**: Automatic generation of secure secrets

See [ENVIRONMENT_SETUP.md](./ENVIRONMENT_SETUP.md) for detailed configuration guide and [API_KEYS_REFERENCE.md](./API_KEYS_REFERENCE.md) for a quick reference of all required API keys.

## 📋 Prerequisites

1. **Anthropic API Key** - Get from https://console.anthropic.com/
   ```bash
   export ANTHROPIC_API_KEY='sk-ant-...'
   ```

2. **Node.js** and **npm** - https://nodejs.org/

3. **jq** - Will auto-install via homebrew if missing

4. **Runloop API access** - Already configured in scripts

## 💰 Cost Estimate

| Item | Cost |
|------|------|
| Runloop devboxes (7 x LARGE) | ~$21 |
| Claude API tokens | ~$5-10 |
| **Total** | **~$26-31** |

**Time:** ~3-4 hours total

**Note:** Devboxes automatically shutdown after completion, so no ongoing costs.

## 📊 Monitoring

While agents run, monitor progress at:
```bash
open http://localhost:3999
```

The dashboard shows:
- Real-time progress for each agent (0-100%)
- Current status (creating/running/complete/failed)
- DevBox IDs for debugging

## 📁 Output Files

After completion, you'll have:

```
agent-1-summary.md  # Database & Types implementation summary
agent-2-summary.md  # Upload Service implementation summary
agent-3-summary.md  # Vision Service implementation summary
agent-4-summary.md  # LLM Service implementation summary
agent-5-summary.md  # Orchestrator implementation summary
agent-6-summary.md  # Listing Service implementation summary
agent-7-summary.md  # PWA Frontend implementation summary
```

Each summary contains:
- List of all files created
- Brief description of each component
- Implementation notes and decisions

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Next.js 14 PWA (Port 3000)            │
│  - Camera capture interface                             │
│  - Product inventory management                         │
│  - Admin dashboard                                      │
└─────────────────────────────────────────────────────────┘
                            │
        ┌───────────────────┼───────────────────┐
        ▼                   ▼                   ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│Upload Service│    │ Orchestrator │    │Listing Service│
│  (Port 3001) │    │  (Port 3005) │    │  (Port 3006) │
└──────────────┘    └──────────────┘    └──────────────┘
                            │
                    ┌───────┴───────┐
                    ▼               ▼
            ┌──────────────┐ ┌──────────────┐
            │Vision Service│ │ LLM Service  │
            │  (Port 3003) │ │  (Port 3004) │
            └──────────────┘ └──────────────┘
                            │
                    ┌───────┴───────┐
                    ▼               ▼
            ┌──────────────┐ ┌──────────────┐
            │  PostgreSQL  │ │    Redis     │
            │  (Port 5432) │ │  (Port 6379) │
            └──────────────┘ └──────────────┘
```

## 🔧 How It Works

### 1. Agent Creation
Each agent gets its own isolated Runloop devbox (secure microVM) with:
- Full Linux environment
- Node.js, TypeScript, build tools
- Git for version control
- 8-hour keep-alive (configurable)

### 2. Claude Integration
The system:
1. Extracts agent-specific prompts from `RUNLOOP_PROMPTS.md`
2. Sends comprehensive instructions to Claude API
3. Claude generates complete, production-ready code
4. Code is written to the devbox filesystem
5. Dependencies are installed automatically
6. TypeScript is compiled and validated

### 3. Quality Assurance
Each agent:
- ✅ Creates all specified files
- ✅ Installs all dependencies
- ✅ Compiles TypeScript successfully
- ✅ Commits to git
- ✅ Creates backup archive
- ✅ Generates detailed summary

### 4. Automatic Cleanup
After each agent completes:
- All work is saved
- Summary is exported
- Devbox is shut down (saves costs)
- Progress updated on dashboard

## 🛠️ Manual Operations

### View Individual Agent Status
```bash
# List all devboxes
curl -s -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes | jq '.'

# Check specific devbox
curl -s -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  https://api.runloop.ai/v1/devboxes/dbx_XXXXX | jq '.'
```

### Clean Up Stuck Devboxes
```bash
./cleanup-devboxes.sh
```

### Restart Monitor
```bash
kill $(cat .monitor.pid) 2>/dev/null || true
rm .monitor.pid
node monitor-server.js &
echo $! > .monitor.pid
```

### Run Specific Agent Only
```bash
# Edit start-agents.sh and comment out agents you don't want to run
# Then run:
./start-agents.sh
```

## 🔍 Troubleshooting

### "ANTHROPIC_API_KEY not set"
```bash
export ANTHROPIC_API_KEY='sk-ant-your-key-here'
# Add to ~/.zshrc or ~/.bashrc to persist
```

### "Failed to create devbox"
- Check Runloop dashboard: https://platform.runloop.ai/
- Verify API key is valid
- Check for resource limits

### "Agent stuck at X%"
- Check dashboard: http://localhost:3999
- View agent logs in corresponding summary file
- Manual cleanup: `./cleanup-devboxes.sh`

### "Dashboard not loading"
```bash
# Restart monitor
kill $(cat .monitor.pid) 2>/dev/null || true
node monitor-server.js &
echo $! > .monitor.pid
open http://localhost:3999
```

## 📦 What Gets Created

### Agent 1: Database & Types
```
services/database/
  schema.sql              # PostgreSQL schema
  migrations/001_initial.sql  # Migration script
  seed.sql                # Test data
packages/shared-types/
  src/index.ts            # TypeScript interfaces
  package.json
packages/db-client/
  src/index.ts            # Database client wrapper
  package.json
```

### Agent 2: Upload Service
```
services/upload/
  src/
    index.ts              # Express server
    storage/
      cloudinary.ts       # Cloudinary integration
      imagekit.ts         # ImageKit fallback
    processor.ts          # Sharp image processing
  package.json
  Dockerfile
  README.md
```

### Agent 3: Vision Service
```
services/vision/
  src/
    index.ts              # Express server
    providers/
      google.ts           # Google Cloud Vision
      azure.ts            # Azure Computer Vision
      aws.ts              # AWS Rekognition
    normalizer.ts         # Response normalization
  package.json
  Dockerfile
```

### Agent 4: LLM Service
```
services/gpt/
  src/
    index.ts              # Express server
    providers/
      gemini.ts           # Google Gemini
      groq.ts             # Groq
      together.ts         # Together AI
    prompts.ts            # Prompt templates
  package.json
  Dockerfile
```

### Agent 5: Orchestrator
```
services/orchestrator/
  src/
    index.ts              # Main server
    queue.ts              # Bull queue setup
    worker.ts             # Job processor
    websocket.ts          # Socket.io setup
    clients/
      vision.ts           # Vision API client
      llm.ts              # LLM API client
  package.json
  Dockerfile
```

### Agent 6: Listing Service
```
services/listing/
  src/
    index.ts              # Express server
    platforms/
      ebay.ts             # eBay Trading API
      facebook.ts         # Facebook Graph API
    category-mapper.ts    # Category mapping logic
  package.json
  Dockerfile
```

### Agent 7: PWA Frontend
```
app/
  (customer)/
    page.tsx              # Camera capture interface
    inventory/page.tsx    # Product list
    product/[id]/page.tsx # Product detail
  admin/
    page.tsx              # Admin dashboard
    financials/page.tsx   # Financial tracking
    health/page.tsx       # System health
  api/
    upload/route.ts       # Upload proxy
    analyze/route.ts      # Analysis proxy
    products/route.ts     # Product queries
    listings/route.ts     # Listing proxy
components/
  CameraCapture.tsx       # Camera component
  ProductCard.tsx         # Product display
  AdminDashboard.tsx      # Dashboard component
public/
  manifest.json           # PWA manifest
  sw.js                   # Service worker
next.config.js            # Next.js config with PWA
package.json
```

## 🎯 Production Deployment

After agents complete, you'll have a complete codebase ready for deployment:

### 1. Collect All Code
Each agent's work is saved in its devbox. To collect everything:
- Review the `agent-X-summary.md` files
- Code is production-ready
- All dependencies are specified in package.json files

### 2. Set Up Infrastructure
```bash
# Start PostgreSQL and Redis
docker-compose up -d

# Or use cloud providers:
# - PostgreSQL: AWS RDS, Google Cloud SQL, Supabase
# - Redis: AWS ElastiCache, Redis Cloud, Upstash
```

### 3. Deploy Services
Each service can be deployed independently:
- **Container**: Each has a Dockerfile
- **Platform**: Fly.io, Railway, Render, AWS ECS
- **Serverless**: AWS Lambda, Google Cloud Functions

### 4. Environment Variables
Each service needs:
```bash
# Agent 2 - Upload Service
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=

# Agent 3 - Vision Service
GOOGLE_CLOUD_PROJECT_ID=
AZURE_VISION_KEY=
AWS_ACCESS_KEY_ID=

# Agent 4 - LLM Service
GEMINI_API_KEY=
GROQ_API_KEY=
TOGETHER_AI_API_KEY=

# Agent 5 - Orchestrator
REDIS_URL=

# Agent 6 - Listing Service
EBAY_APP_ID=
EBAY_CERT_ID=
FACEBOOK_APP_ID=
FACEBOOK_APP_SECRET=

# All services
DATABASE_URL=postgres://...
```

## 🔐 Security Notes

- API keys are never stored in code
- All secrets use environment variables
- Devboxes are isolated and ephemeral
- No data persists after shutdown
- Production deployment needs proper secret management

## 📚 Additional Resources

- **Runloop Docs**: https://docs.runloop.ai/
- **Claude API**: https://docs.anthropic.com/
- **Project Prompts**: See `RUNLOOP_PROMPTS.md`
- **Architecture Details**: See individual agent summaries

## 🤝 Support

For issues:
1. Check `agent-X-summary.md` files for details
2. Review dashboard at http://localhost:3999
3. Check devbox status via Runloop API
4. See troubleshooting section above

## 📝 License

This is an automated build system. The generated code is yours to use as needed.

---

**Ready to build?**

```bash
export ANTHROPIC_API_KEY='sk-ant-your-key-here'
./run.sh
```

🚀 **Watch the magic happen!**
