# Local Development Setup Guide

This guide will help you set up ListLift AI for local development and testing.

## 🚀 Quick Start

```bash
# 1. Clone and navigate to the project
cd /Users/jonan/src/claudebox/listlift-ai

# 2. Set up API keys (required)
npm run setup

# 3. Start local development environment
npm run dev
```

## 📋 Prerequisites

### Required Software
- **Node.js 18+** - [Download here](https://nodejs.org/)
- **Docker & Docker Compose** - [Download here](https://www.docker.com/products/docker-desktop/)
- **Git** - Usually pre-installed on macOS

### Required API Keys (Minimum)
- **Anthropic Claude** - [Get key here](https://console.anthropic.com/)
- **Groq** - [Get key here](https://console.groq.com/keys)
- **At least one image storage service**:
  - **Cloudinary** - [Get key here](https://cloudinary.com/console) (recommended)
  - **ImageKit** - [Get key here](https://imagekit.io/dashboard/developer/api-keys)

## 🔧 Step-by-Step Setup

### Step 1: Verify Prerequisites

```bash
# Check Node.js version
node --version  # Should be 18+

# Check Docker
docker --version
docker-compose --version

# Check Git
git --version
```

### Step 2: Set Up API Keys

```bash
# Run the interactive setup script
npm run setup
```

This will:
- ✅ Prompt for all required API keys
- ✅ Open relevant dashboards automatically
- ✅ Validate your configuration
- ✅ Generate secure secrets
- ✅ Save everything to `.env`

### Step 3: Install Dependencies

```bash
# Install all package dependencies
npm install

# Build the environment loader package
cd packages/env-loader
npm install
npm run build
cd ../..
```

### Step 4: Start Local Services

```bash
# Start all services with Docker Compose
npm run dev
```

This will start:
- **PostgreSQL Database** (port 5432)
- **Redis Cache** (port 6379)
- **Upload Service** (port 3001)
- **Vision Service** (port 3003)
- **LLM Service** (port 3004)
- **Orchestrator Service** (port 3005)
- **Listing Service** (port 3006)
- **Frontend** (port 3000)

### Step 5: Verify Setup

```bash
# Check if services are running
curl http://localhost:3001/health  # Upload service
curl http://localhost:3005/health  # Orchestrator service

# Check Docker containers
docker-compose ps
```

## 🧪 Testing the System

### Test Image Upload

```bash
# Test the upload service
curl -X POST http://localhost:3001/upload \
  -F "image=@/path/to/your/image.jpg"
```

### Test AI Services

```bash
# Test Groq API (if configured)
curl -X POST http://localhost:3004/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "Describe this image", "image_url": "https://example.com/image.jpg"}'
```

### Test Database Connection

```bash
# Connect to local PostgreSQL
docker exec -it listlift-ai-postgres-1 psql -U listlift -d listlift_ai
```

## 🔍 Troubleshooting

### Common Issues

#### 1. Docker Not Running
```bash
# Start Docker Desktop, then:
docker-compose up -d
```

#### 2. Port Conflicts
```bash
# Check what's using the ports
lsof -i :3000
lsof -i :3001
lsof -i :5432

# Stop conflicting services or change ports in docker-compose.yml
```

#### 3. API Key Issues
```bash
# Test your API keys
./fix-api-keys.sh

# Or re-run setup
npm run setup
```

#### 4. Database Connection Issues
```bash
# Reset database
npm run dev:clean
npm run dev
```

#### 5. Service Not Starting
```bash
# Check logs
docker-compose logs upload-service
docker-compose logs postgres

# Restart specific service
docker-compose restart upload-service
```

### Environment Issues

#### Check Environment Variables
```bash
# Verify .env file
cat .env | grep -E "(API_KEY|SECRET|URL)"

# Test environment loading
source .env
echo $GROQ_API_KEY
```

#### Missing Dependencies
```bash
# Reinstall everything
rm -rf node_modules package-lock.json
npm install

# Rebuild packages
npm run build:packages
```

## 🛠️ Development Commands

```bash
# Start development environment
npm run dev

# Start with rebuild
npm run dev:build

# Stop services
npm run dev:down

# Clean everything (removes volumes)
npm run dev:clean

# Build all packages
npm run build

# Run tests
npm run test

# Lint code
npm run lint
```

## 📁 Project Structure

```
listlift-ai/
├── packages/
│   ├── env-loader/          # Environment management
│   ├── db-client/           # Database client
│   └── shared-types/        # Shared TypeScript types
├── services/
│   ├── database/            # Database schema and migrations
│   └── upload/              # Upload service (if exists)
├── agent-*-output/          # Generated agent outputs
├── docker-compose.yml       # Local development setup
├── .env                     # Environment variables
└── setup-api-keys.sh        # API key setup script
```

## 🔄 Development Workflow

### 1. Make Changes
- Edit service code in `agent-*-output/services/`
- Update environment variables in `.env`
- Modify Docker configuration in `docker-compose.yml`

### 2. Test Changes
```bash
# Restart affected services
docker-compose restart upload-service

# Or restart everything
npm run dev:down
npm run dev
```

### 3. Deploy Changes
```bash
# Build and test
npm run build
npm run test

# Deploy to production (when ready)
./deploy.sh
```

## 🎯 Local Testing Scenarios

### Scenario 1: Test Image Upload
1. Start services: `npm run dev`
2. Upload an image via the frontend or API
3. Check if it's stored in your configured image service
4. Verify database record is created

### Scenario 2: Test AI Integration
1. Ensure AI API keys are configured
2. Upload an image with text
3. Test vision analysis
4. Test LLM description generation

### Scenario 3: Test Full Pipeline
1. Upload an image
2. Run through vision analysis
3. Generate AI description
4. Create marketplace listing
5. Verify end-to-end flow

## 💡 Tips for Local Development

1. **Use Local Docker**: Faster than cloud services for development
2. **Monitor Logs**: Use `docker-compose logs -f` to watch service logs
3. **Hot Reload**: Services auto-reload when you change code
4. **Environment Variables**: Always use the centralized `.env` file
5. **API Keys**: Test with development keys first, production keys later
6. **Database**: Use local PostgreSQL for faster development
7. **Debugging**: Use browser dev tools and service logs for debugging

## 🆘 Getting Help

If you run into issues:

1. **Check the logs**: `docker-compose logs [service-name]`
2. **Verify environment**: `cat .env`
3. **Test API keys**: `./fix-api-keys.sh`
4. **Reset everything**: `npm run dev:clean && npm run dev`
5. **Check this guide**: Look for your specific error above

## 🚀 Next Steps

Once local setup is working:

1. **Test all services** individually
2. **Run the full agent deployment**: `./start-agents.sh`
3. **Deploy to production**: `./deploy.sh`
4. **Set up monitoring**: Configure Sentry/Datadog if needed

Happy coding! 🎉
