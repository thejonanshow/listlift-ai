# ListLift AI - Deployment & Production Guide

## 🚀 Quick Start (Local Development)

### Prerequisites
- Node.js 18+ and npm
- PostgreSQL 14+
- Environment variables configured (see below)

### Setup Steps

1. **Clone and Install**
```bash
cd /Users/jonan/src/claudebox/listlift-ai
npm install
cd app-frontend && npm install
cd ../backend-api && npm install
```

2. **Configure Environment**
```bash
# Copy the .env file (already configured)
# Verify database connection
psql $DATABASE_URL -c "SELECT 1"
```

3. **Start Services**

Terminal 1 - Backend API:
```bash
cd backend-api
npm run dev
```

Terminal 2 - Frontend:
```bash
cd app-frontend
npm run dev
```

4. **Access Application**
- Frontend: http://localhost:3000
- Backend API: http://localhost:3001
- API Health: http://localhost:3001/health

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│            Next.js PWA (Port 3000)                  │
│  - Camera capture                                   │
│  - Real-time WebSocket updates                      │
│  - Product inventory management                     │
└─────────────────────────────────────────────────────┘
                       │
                       │ HTTP + WebSocket
                       ▼
┌─────────────────────────────────────────────────────┐
│         Backend API (Port 3001)                     │
│  - Express.js REST API                              │
│  - Socket.io WebSocket server                       │
│  - Unified AI service (Vision + LLM)                │
│  - Image upload & processing                        │
└─────────────────────────────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        ▼              ▼              ▼
┌─────────────┐ ┌─────────────┐ ┌─────────────┐
│  Cloudinary │ │   Neon DB   │ │ Claude AI   │
│   Storage   │ │  PostgreSQL │ │ Google Vision│
└─────────────┘ └─────────────┘ └─────────────┘
```

---

## 🔧 Configuration

### Required Environment Variables

**Backend API (.env)**
```bash
# Database
DATABASE_URL=postgresql://user:pass@host/db

# Storage
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret

# AI Services
ANTHROPIC_API_KEY=sk-ant-...
GOOGLE_CLOUD_PROJECT_ID=your-project
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json

# Server
PORT=3001
FRONTEND_URL=http://localhost:3000
NODE_ENV=development
```

**Frontend (.env.local)**
```bash
NEXT_PUBLIC_API_URL=http://localhost:3001
NEXT_PUBLIC_WS_URL=http://localhost:3001
```

### Optional Environment Variables

```bash
# Cache
REDIS_URL=redis://...

# Additional AI Providers (fallback)
AZURE_VISION_KEY=...
AWS_ACCESS_KEY_ID=...
```

---

## 🧪 Testing

### Run Tests
```bash
cd backend-api
npm test
```

### Test Coverage
```bash
npm test -- --coverage
```

### Test Specific File
```bash
npm test -- tests/api.test.ts
```

### Manual Testing Checklist

- [ ] Image upload via camera
- [ ] Image upload via file picker
- [ ] Real-time status updates
- [ ] AI analysis completion
- [ ] Product list display
- [ ] Product detail modal
- [ ] WebSocket connection
- [ ] Offline functionality (PWA)

---

## 📦 Production Deployment

### Option 1: Docker Deployment (Recommended)

**Build Docker Images**
```bash
# Backend
cd backend-api
docker build -t listlift-backend .

# Frontend
cd ../app-frontend
docker build -t listlift-frontend .
```

**Run with Docker Compose**
```bash
docker-compose -f docker-compose.prod.yml up -d
```

### Option 2: Platform Deployment

#### Backend API (Fly.io / Railway / Render)

1. **Install CLI**
```bash
# Fly.io
curl -L https://fly.io/install.sh | sh

# Railway
npm i -g @railway/cli

# Render - use web interface
```

2. **Deploy**
```bash
# Fly.io
cd backend-api
fly launch
fly secrets set ANTHROPIC_API_KEY=...
fly secrets set DATABASE_URL=...
fly deploy

# Railway
cd backend-api
railway login
railway init
railway up
```

3. **Set Environment Variables**
Use the platform's dashboard or CLI to set all required variables.

#### Frontend (Vercel / Netlify)

1. **Connect Repository**
- Link GitHub repo to Vercel/Netlify
- Set build command: `npm run build`
- Set output directory: `.next`

2. **Environment Variables**
```bash
NEXT_PUBLIC_API_URL=https://your-backend.fly.dev
NEXT_PUBLIC_WS_URL=wss://your-backend.fly.dev
```

3. **Deploy**
Push to main branch → auto-deploy

---

## 🗄️ Database Setup

### Neon.tech (Recommended - Free tier available)

1. **Create Database**
```bash
# Visit https://neon.tech
# Create project → Get connection string
```

2. **Initialize Schema**
```bash
psql $DATABASE_URL -f services/database/schema.sql
```

### Local PostgreSQL

```bash
# Install PostgreSQL
brew install postgresql@14  # macOS
sudo apt install postgresql-14  # Ubuntu

# Create database
createdb listlift

# Set connection string
DATABASE_URL=postgresql://localhost/listlift
```

---

## 🔐 Security Checklist

- [ ] All API keys in environment variables (not in code)
- [ ] CORS configured for production domains only
- [ ] HTTPS enabled for production
- [ ] Database connection uses SSL
- [ ] File upload size limits enforced
- [ ] Rate limiting implemented
- [ ] Input validation on all endpoints
- [ ] Error messages don't leak sensitive info

---

## 📊 Monitoring & Logging

### Health Check Endpoint
```bash
curl http://localhost:3001/health
```

Response:
```json
{
  "status": "ok",
  "timestamp": "2025-10-08T12:00:00.000Z",
  "services": {
    "database": "connected",
    "storage": "configured",
    "ai": "configured"
  }
}
```

### Logging

Backend logs include:
- 📤 Upload events
- 🔍 AI analysis progress
- 🔌 WebSocket connections
- ❌ Error traces
- 📊 Database queries

### Monitoring Tools

**Recommended:**
- **Sentry** - Error tracking
- **LogRocket** - Session replay
- **Uptime Robot** - Availability monitoring
- **Grafana** - Metrics dashboard

---

## 🚨 Troubleshooting

### Issue: Images not persisting after page reload

**Cause:** Database not properly storing image URLs
**Solution:**
1. Check DATABASE_URL is set
2. Verify schema is initialized: `psql $DATABASE_URL -c "SELECT * FROM products LIMIT 1"`
3. Check backend logs for database errors

### Issue: AI descriptions are generic/fallback

**Cause:** AI API keys not configured
**Solution:**
1. Verify ANTHROPIC_API_KEY is set: `echo $ANTHROPIC_API_KEY`
2. Check API key validity
3. Review backend logs for AI service initialization

### Issue: WebSocket not connecting

**Cause:** CORS or network configuration
**Solution:**
1. Check NEXT_PUBLIC_WS_URL matches backend
2. Verify FRONTEND_URL in backend .env
3. Test WebSocket manually: `wscat -c ws://localhost:3001`

### Issue: Camera not starting

**Cause:** Browser permissions or HTTPS required
**Solution:**
1. Ensure HTTPS in production (camera requires secure context)
2. Check browser permissions
3. Use file upload as fallback

---

## 🔄 CI/CD Pipeline

### GitHub Actions Example

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
      - run: cd backend-api && npm ci
      - run: cd backend-api && npm test

  deploy-backend:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: superfly/flyctl-actions/setup-flyctl@master
      - run: cd backend-api && flyctl deploy

  deploy-frontend:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: amondnet/vercel-action@v20
        with:
          vercel-token: ${{ secrets.VERCEL_TOKEN }}
```

---

## 📈 Performance Optimization

### Frontend
- ✅ Image lazy loading
- ✅ Progressive image loading with thumbnails
- ✅ WebSocket for real-time updates (no polling)
- ✅ PWA caching strategy
- 🔄 Code splitting (Next.js automatic)

### Backend
- ✅ Async AI processing (non-blocking)
- ✅ Image optimization with Sharp
- ✅ Database connection pooling
- ✅ Efficient WebSocket broadcasting
- 🔄 Consider: Redis caching for products
- 🔄 Consider: CDN for static assets

### Database
- ✅ Indexed status and category columns
- ✅ UUID primary keys
- 🔄 Consider: Read replicas for scaling

---

## 📚 API Documentation

### Endpoints

**POST /upload**
- Upload image and create product
- Body: multipart/form-data with 'image' file
- Returns: Product object with ID

**GET /products**
- List all products
- Returns: Array of products

**GET /products/:id**
- Get single product
- Returns: Product object

**PATCH /products/:id**
- Update product
- Body: JSON with fields to update
- Returns: Updated product

**DELETE /products/:id**
- Delete product
- Returns: Success confirmation

### WebSocket Events

**Client → Server:**
- `ping` - Heartbeat

**Server → Client:**
- `product:created` - New product created
- `product:analyzing` - AI analysis started
- `product:vision_complete` - Vision analysis done
- `product:ready` - Full analysis complete
- `product:updated` - Product updated
- `product:deleted` - Product deleted
- `product:error` - Error occurred
- `pong` - Heartbeat response

---

## 🎯 Future Enhancements

### High Priority
- [ ] User authentication
- [ ] Multi-user support
- [ ] Bulk upload
- [ ] eBay/Facebook listing integration
- [ ] Price history tracking

### Medium Priority
- [ ] Mobile apps (React Native)
- [ ] Inventory export (CSV/Excel)
- [ ] Analytics dashboard
- [ ] Email notifications
- [ ] Barcode scanning

### Low Priority
- [ ] Dark mode
- [ ] Multiple languages
- [ ] Advanced search/filters
- [ ] Tags and collections

---

## 📞 Support

For issues:
1. Check logs: `npm run dev` with verbose output
2. Review this guide
3. Check GitHub issues
4. Contact: support@listlift.ai

---

**Built with ❤️ using Claude AI**
