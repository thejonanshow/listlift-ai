# ListLift AI - Getting Started Guide

## Prerequisites

- Node.js 20+
- Docker Desktop
- Git
- A code editor (VS Code recommended)

## Step 1: Initial Setup (15 minutes)

### Run Express Setup

```bash
cd /Users/jonan/src/claudebox/listlift-ai
chmod +x express-setup.sh
./express-setup.sh
```

The script will:
1. Open API signup pages in your browser
2. Guide you through credential collection
3. Save everything to `.env`
4. Initialize project structure

### What You Need

Minimum requirements (5 APIs):
- ✅ Google Gemini API key (FREE)
- ✅ Groq API key (FREE)
- ✅ Cloudinary account (FREE)
- ✅ Neon database (FREE)
- ✅ Upstash Redis (FREE)

Optional for more capacity:
- Azure Computer Vision
- AWS Rekognition
- Together AI
- Hugging Face

## Step 2: Start Infrastructure (2 minutes)

```bash
# Start PostgreSQL and Redis
docker-compose up -d

# Verify they're running
docker ps
```

You should see:
- `listlift-db` (PostgreSQL)
- `listlift-redis` (Redis)

## Step 3: Create Runloop Agents (5 minutes)

### Option A: Manual (via Runloop UI)

1. Go to https://runloop.ai
2. Create 7 new agents
3. Copy prompts from `RUNLOOP_PROMPTS.md`
4. Paste into each agent
5. Start agents in order:
   - Agent 1 first (wait for completion)
   - Agents 2, 3, 4, 6 in parallel
   - Agent 5 after 3 & 4
   - Agent 7 last

### Option B: Programmatic (via API)

```bash
# Create script to use Runloop API
# API Key: ak_31CVQbjyf6AUt182lOKjg

curl -X POST https://api.runloop.ai/v1/devboxes \
  -H "Authorization: Bearer ak_31CVQbjyf6AUt182lOKjg" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "listlift-agent-1-database",
    "repository": "YOUR_GITHUB_REPO",
    "branch": "agent-1-database"
  }'

# Repeat for all 7 agents
```

## Step 4: Monitor Progress (12 hours - autonomous)

### Check Agent Status

Visit Runloop dashboard to see:
- ✅ Agent 1: Database (2-3 hours)
- ✅ Agent 2: Upload (3-4 hours)
- ✅ Agent 3: Vision (3-4 hours)
- ✅ Agent 4: LLM (3-4 hours)
- ✅ Agent 5: Orchestrator (2-3 hours)
- ✅ Agent 6: Listing (3-4 hours)
- ✅ Agent 7: PWA (4-6 hours)

### You'll Receive Notification

When all agents complete, you'll get notification to deploy.

## Step 5: Deploy (5 minutes)

```bash
# Deploy to production
chmod +x deploy.sh
./deploy.sh
```

This will:
1. Deploy frontend to Vercel
2. Deploy backend services
3. Run migrations
4. Run smoke tests
5. Output live URLs

## Step 6: Install PWA

### On iOS:
1. Visit your deployed URL in Safari
2. Tap Share button
3. Tap "Add to Home Screen"
4. App icon appears on home screen

### On Android:
1. Visit your deployed URL in Chrome
2. Tap "Install" banner
3. App icon appears

### On Desktop:
1. Visit URL in Chrome/Edge
2. Click install icon in address bar
3. App opens in own window

## Troubleshooting

### Docker not starting
```bash
# Reset Docker
docker-compose down -v
docker-compose up -d
```

### Database connection fails
```bash
# Check DATABASE_URL in .env
# Should be: postgresql://user:pass@host:5432/listlift
```

### Agents failing
```bash
# Check agent logs in Runloop dashboard
# Common issues:
# - Missing dependencies (add to package.json)
# - Type errors (check shared-types package)
# - API errors (check credentials)
```

### Can't deploy
```bash
# Ensure all agents completed
# Check that tests pass:
npm run test:all
```

## Next Steps

After deployment:

1. **Test the System**
   - Upload a test image
   - Verify AI analysis works
   - Create a test listing

2. **Configure Domain**
   - Add custom domain in Vercel
   - Update .env with production URLs

3. **Add More Providers**
   - Sign up for additional vision/LLM APIs
   - Add to .env
   - Restart services

4. **Monitor Usage**
   - Check admin dashboard
   - Track API costs
   - Monitor free tier usage

5. **Scale**
   - Add more API providers as needed
   - Upgrade database if > 50K products
   - Enable CDN for images

## Getting Help

- **Documentation:** See `/docs` folder
- **Agent Issues:** Check `RUNLOOP_PROMPTS.md`
- **API Errors:** Check `.env.example` for correct format
- **Deployment:** See `docs/deployment/`

## Quick Reference

```bash
# Start development
npm run dev:all

# Start only backend
npm run dev:backend

# Start only frontend
npm run dev:frontend

# Run tests
npm run test:all

# Run migrations
npm run migrate

# Seed database
npm run seed

# Check service health
docker-compose ps

# View logs
docker-compose logs -f

# Deploy
./deploy.sh
```

## Success Checklist

- [ ] All prerequisites installed
- [ ] Express setup completed
- [ ] .env file configured
- [ ] Docker running (postgres + redis)
- [ ] 7 Runloop agents created
- [ ] All agents completed successfully
- [ ] Tests passing
- [ ] Deployed to production
- [ ] PWA installs on phone
- [ ] Can upload and analyze images
- [ ] Can create listings

**Estimated total time: 12-14 hours (mostly autonomous)**
**Your active time: ~20 minutes**

🎉 You're ready to start flipping with AI!
