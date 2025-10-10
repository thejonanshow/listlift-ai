# API Keys Reference Guide

This guide provides a quick reference for all API keys needed by the ListLift AI system.

## 🚀 Quick Setup

Run the comprehensive setup script:
```bash
npm run setup
```

## 📋 Required API Keys

### Core AI/LLM Services (Required)

| Service | Dashboard | Key Format | Purpose |
|---------|-----------|------------|---------|
| **Anthropic Claude** | [console.anthropic.com](https://console.anthropic.com/) | `sk-ant-api03-...` | Primary AI for code generation |
| **Groq** | [console.groq.com/keys](https://console.groq.com/keys) | `gsk_...` | Fast AI inference |
| **Google Gemini** | [aistudio.google.com](https://aistudio.google.com/app/apikey) | `AIza...` | AI text generation |
| **Together AI** | [api.together.xyz](https://api.together.xyz/settings/api-keys) | `...` | Open-source models |

### Image Storage (At least one required)

| Service | Dashboard | Keys Needed | Purpose |
|---------|-----------|-------------|---------|
| **Cloudinary** | [cloudinary.com/console](https://cloudinary.com/console) | Cloud Name, API Key, API Secret | Primary image storage |
| **ImageKit** | [imagekit.io/dashboard](https://imagekit.io/dashboard/developer/api-keys) | Public Key, Private Key, URL Endpoint | Fallback image storage |

### Vision Services (Optional but recommended)

| Service | Dashboard | Key Format | Purpose |
|---------|-----------|------------|---------|
| **Google Cloud Vision** | [console.cloud.google.com](https://console.cloud.google.com/) | Project ID | Image analysis |
| **Azure Computer Vision** | [portal.azure.com](https://portal.azure.com/) | API Key | Image analysis |
| **AWS Rekognition** | [console.aws.amazon.com](https://console.aws.amazon.com/iam/) | Access Key ID, Secret Key | Image analysis |

### Marketplace APIs (Optional)

| Service | Dashboard | Keys Needed | Purpose |
|---------|-----------|-------------|---------|
| **eBay** | [developer.ebay.com](https://developer.ebay.com/my/keys) | App ID, Cert ID, Dev ID | Marketplace integration |
| **Facebook Marketplace** | [developers.facebook.com](https://developers.facebook.com/apps/) | App ID, App Secret | Social commerce |

### Database & Cache

| Service | Dashboard | Configuration | Purpose |
|---------|-----------|---------------|---------|
| **Neon Database** | [console.neon.tech](https://console.neon.tech/) | Connection String | Production database |
| **Upstash Redis** | [console.upstash.com](https://console.upstash.com/) | Connection String | Production cache |

### Monitoring (Optional)

| Service | Dashboard | Key Format | Purpose |
|---------|-----------|------------|---------|
| **Sentry** | [sentry.io/settings](https://sentry.io/settings/projects/) | DSN URL | Error monitoring |
| **Datadog** | [app.datadoghq.com](https://app.datadoghq.com/organization-settings/api-keys) | API Key | Monitoring & analytics |

## 🔧 Environment Variables

All API keys are stored in the `.env` file:

```bash
# Core AI/LLM Services
ANTHROPIC_API_KEY=sk-ant-api03-...
GROQ_API_KEY=gsk_...
GEMINI_API_KEY=AIza...
TOGETHER_AI_API_KEY=...

# Image Storage
CLOUDINARY_CLOUD_NAME=your-cloud-name
CLOUDINARY_API_KEY=your-api-key
CLOUDINARY_API_SECRET=your-api-secret

IMAGEKIT_PUBLIC_KEY=public_...
IMAGEKIT_PRIVATE_KEY=private_...
IMAGEKIT_URL_ENDPOINT=https://ik.imagekit.io/your-id

# Vision Services
GOOGLE_CLOUD_PROJECT_ID=your-project-id
AZURE_VISION_KEY=your-azure-key
AWS_ACCESS_KEY_ID=AKIA...
AWS_SECRET_ACCESS_KEY=your-secret-key

# Marketplace APIs
EBAY_APP_ID=YourAppId-...
EBAY_CERT_ID=YourCertId-...
EBAY_DEV_ID=YourDevId-...

FACEBOOK_APP_ID=123456789012345
FACEBOOK_APP_SECRET=your-app-secret

# Database & Cache
DATABASE_URL=postgresql://user:password@host:port/database
REDIS_URL=redis://user:password@host:port

# Monitoring
SENTRY_DSN=https://...
DATADOG_API_KEY=your-datadog-key

# Security (auto-generated)
JWT_SECRET=your-jwt-secret
ENCRYPTION_KEY=your-encryption-key
```

## 🚀 Setup Commands

```bash
# Comprehensive API key setup
npm run setup

# Environment setup (alternative)
npm run setup-env

# Quick fix for API keys
./fix-api-keys.sh

# Start development
npm run dev

# Deploy agents
./start-agents.sh
```

## 🔍 Validation

The setup script automatically validates:
- ✅ At least one AI/LLM service is configured
- ✅ At least one image storage service is configured
- ✅ Database configuration is valid
- ✅ All required environment variables are set

## 🛠️ Troubleshooting

### Invalid API Key Error
```bash
# Test your API key
curl -s "https://api.groq.com/openai/v1/chat/completions" \
  -H "Authorization: Bearer $GROQ_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"llama-3.3-70b-versatile","messages":[{"role":"user","content":"test"}]}'
```

### Missing Environment Variables
```bash
# Check your .env file
cat .env | grep -E "(API_KEY|SECRET|URL)"

# Reload environment
source .env
```

### Service Configuration Issues
```bash
# Validate service configuration
./setup-api-keys.sh
```

## 💡 Tips

1. **Start with Core Services**: Configure Anthropic Claude and Groq first
2. **Image Storage**: Cloudinary is recommended as primary, ImageKit as fallback
3. **Development vs Production**: Use local Docker for development, cloud services for production
4. **Security**: Never commit `.env` files to version control
5. **Rotation**: Rotate API keys regularly in production

## 📞 Support

If you encounter issues:
1. Check the troubleshooting section above
2. Verify your API keys are valid and have proper permissions
3. Ensure your `.env` file is properly formatted
4. Run the validation script: `./setup-api-keys.sh`
