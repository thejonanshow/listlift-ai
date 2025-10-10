# Environment Setup Guide

This guide explains how to set up the centralized environment management system for ListLift AI.

## Overview

The ListLift AI system uses a centralized environment management approach to prevent magic strings from spreading throughout the codebase. All environment variables are managed from a single source and validated before services start.

## Quick Start

1. **Run the setup script:**
   ```bash
   npm run setup
   # or
   ./setup-environment.sh
   ```

2. **Follow the interactive prompts** to configure your API keys and services.

3. **Start the development environment:**
   ```bash
   npm run dev
   ```

## Environment Files

The system supports multiple environment files in order of precedence:

1. `.env` - Primary environment file (created by setup script)
2. `env.development` - Development defaults
3. `env.production` - Production defaults

## Required Services

### Core System
- **Database**: PostgreSQL (local Docker or Neon cloud)
- **Cache**: Redis (local Docker or Upstash cloud)

### AI/LLM Services (At least one required)
- **Anthropic Claude**: Required for code generation
- **Google Gemini**: AI text generation
- **Groq**: Fast AI inference
- **Together AI**: Open-source model access

### Vision Services (Optional)
- **Google Cloud Vision**: Image analysis
- **Azure Computer Vision**: Image analysis
- **AWS Rekognition**: Image analysis

### Image Storage (At least one required)
- **Cloudinary**: Primary image storage
- **ImageKit**: Fallback image storage

### Marketplace APIs (Optional)
- **eBay**: Marketplace integration
- **Facebook Marketplace**: Marketplace integration

## Environment Variables

### Core Configuration
```bash
NODE_ENV=development
DEBUG=true
LOG_LEVEL=debug
```

### Database Configuration
```bash
# Local Docker
DB_USER=listlift
DB_HOST=postgres
DB_NAME=listlift_ai
DB_PASSWORD=listlift123
DB_PORT=5432

# Or Neon Cloud
DATABASE_URL=postgresql://user:password@host:port/database
```

### Redis Configuration
```bash
# Local Docker
REDIS_URL=redis://redis:6379

# Or Upstash Cloud
REDIS_URL=redis://user:password@host:port
```

### Service Ports
```bash
UPLOAD_SERVICE_PORT=3001
VISION_SERVICE_PORT=3003
LLM_SERVICE_PORT=3004
ORCHESTRATOR_SERVICE_PORT=3005
LISTING_SERVICE_PORT=3006
FRONTEND_PORT=3000
```

### AI/LLM API Keys
```bash
ANTHROPIC_API_KEY=sk-ant-...
GEMINI_API_KEY=AIza...
GROQ_API_KEY=gsk_...
TOGETHER_AI_API_KEY=...
HUGGINGFACE_TOKEN=hf_...
```

### Vision API Keys
```bash
GOOGLE_CLOUD_PROJECT_ID=your-project-id
AZURE_VISION_KEY=your-azure-key
AWS_ACCESS_KEY_ID=your-aws-key
AWS_SECRET_ACCESS_KEY=your-aws-secret
AWS_REGION=us-east-1
```

### Image Storage
```bash
# Cloudinary
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret

# ImageKit
IMAGEKIT_PUBLIC_KEY=your-public-key
IMAGEKIT_PRIVATE_KEY=your-private-key
IMAGEKIT_URL_ENDPOINT=your-url-endpoint
```

### Marketplace APIs
```bash
# eBay
EBAY_APP_ID=your-app-id
EBAY_CERT_ID=your-cert-id
EBAY_DEV_ID=your-dev-id

# Facebook
FACEBOOK_APP_ID=your-app-id
FACEBOOK_APP_SECRET=your-app-secret
```

### Security
```bash
JWT_SECRET=your-jwt-secret
ENCRYPTION_KEY=your-encryption-key
```

## Using the Environment Loader

Services can use the centralized environment loader:

```typescript
import { env } from '@listlift/env-loader';

// Validate required environment variables
env.validateServiceConfig('upload', [
  'DB_USER', 'DB_HOST', 'DB_NAME', 'DB_PASSWORD'
]);

// Get configuration
const config = env.getConfig();

// Check if a service is configured
if (env.isConfigured('CLOUDINARY_CLOUD_NAME')) {
  // Use Cloudinary
}

// Get service URLs and ports
const uploadUrl = env.getServiceUrl('upload');
const uploadPort = env.getServicePort('upload');
```

## Docker Integration

The Docker Compose configuration automatically loads environment variables from the centralized `.env` file:

```yaml
version: '3.8'

env_file:
  - .env
  - env.development

services:
  upload-service:
    environment:
      - NODE_ENV=${NODE_ENV:-development}
      - DB_USER=${DB_USER}
      - CLOUDINARY_CLOUD_NAME=${CLOUDINARY_CLOUD_NAME}
      # ... other variables
```

## Development vs Production

### Development
- Uses local Docker containers for database and Redis
- Loads from `env.development` or `.env`
- Includes debug logging and development tools

### Production
- Uses cloud services (Neon, Upstash)
- Loads from `env.production` or `.env`
- Optimized for performance and security

## Troubleshooting

### Missing Environment Variables
If you see errors about missing environment variables:

1. Run the setup script: `npm run setup`
2. Check your `.env` file exists and has the required variables
3. Ensure the environment file is in the project root

### Service Configuration Errors
If services fail to start due to configuration:

1. Check the service logs for specific error messages
2. Verify the required API keys are configured
3. Ensure at least one provider is configured for each service type

### Docker Environment Issues
If Docker services can't access environment variables:

1. Ensure `.env` file exists in the project root
2. Check that variables are properly formatted (no spaces around `=`)
3. Restart Docker services: `npm run dev:down && npm run dev`

## Security Best Practices

1. **Never commit `.env` files** to version control
2. **Use strong, unique secrets** for JWT and encryption keys
3. **Rotate API keys regularly** in production
4. **Use environment-specific configurations** for different deployments
5. **Validate all environment variables** before service startup

## API Key Sources

### Anthropic (Claude)
- Dashboard: https://console.anthropic.com/
- Required for code generation

### Google Gemini
- Dashboard: https://aistudio.google.com/app/apikey
- AI text generation

### Groq
- Dashboard: https://console.groq.com/keys
- Fast AI inference

### Cloudinary
- Dashboard: https://cloudinary.com/console
- Image storage and processing

### ImageKit
- Dashboard: https://imagekit.io/dashboard/developer/api-keys
- Alternative image storage

### Neon Database
- Dashboard: https://console.neon.tech/
- PostgreSQL cloud database

### Upstash Redis
- Dashboard: https://console.upstash.com/
- Redis cloud cache

## Support

If you encounter issues with environment setup:

1. Check the troubleshooting section above
2. Review the service logs for specific error messages
3. Ensure all required API keys are properly configured
4. Verify your environment file format and location
