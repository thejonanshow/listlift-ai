# ListLift AI

AI-powered reseller platform with multi-provider rotation for maximum free-tier usage.

## Features

- 📱 **Progressive Web App** - Installs like native app on iOS/Android
- 📸 **Camera-First Interface** - Snap photos and list instantly
- 🤖 **Multi-Provider AI** - 6 vision APIs, 7 LLM APIs with automatic fallback
- 💰 **Free Tier Rotation** - Process 17,000 products/month for $0
- 📊 **Real-Time Monitoring** - Track costs, revenue, and system health
- 🌐 **Multi-Platform Listings** - eBay and Facebook Marketplace

## Quick Start

```bash
# 1. Run express setup
chmod +x express-setup.sh
./express-setup.sh

# 2. Start infrastructure
docker-compose up -d

# 3. Create Runloop agents from RUNLOOP_PROMPTS.md

# 4. Wait for agents to complete (~12 hours)

# 5. Deploy
./deploy.sh
```

## Architecture

```
PWA Frontend (Next.js) → 7 Backend Microservices → Multi-Provider APIs
```

### Services

1. **Upload Service** (3001) - Image upload with Cloudinary/ImageKit
2. **Vision Service** (3003) - Multi-provider image analysis
3. **LLM Service** (3004) - Multi-provider description generation
4. **Orchestrator** (3005) - Job queue + WebSocket coordination
5. **Listing Service** (3006) - eBay and Facebook integration
6. **PWA Frontend** (3000) - Customer app + Admin dashboard
7. **Database** - PostgreSQL with Neon

## Development

Each service is in its own directory with:
- `src/` - Source code
- `package.json` - Dependencies
- `Dockerfile` - Container configuration
- `README.md` - Service-specific docs

## Deployment

The platform deploys to:
- **Frontend:** Vercel (PWA)
- **Backend Services:** Railway or Docker containers
- **Database:** Neon (PostgreSQL)
- **Cache:** Upstash (Redis)
- **Storage:** Cloudinary

## Environment Variables

See `.env.example` for all required variables.

Critical variables:
- `GEMINI_API_KEY` - Google Gemini for LLM
- `GROQ_API_KEY` - Groq for fast LLM
- `CLOUDINARY_*` - Image storage
- `DATABASE_URL` - PostgreSQL connection
- `REDIS_URL` - Redis connection

## Free Tier Capacity

With all providers configured:
- 17,000 image analyses/month
- 32M LLM tokens/month
- 50,000 products stored
- 25GB image storage

## License

MIT

## Support

For issues, see documentation in `/docs` or create an issue on GitHub.
