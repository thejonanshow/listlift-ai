#!/bin/bash
# Comprehensive API Key Setup Script for ListLift AI
# This script prompts for all required API keys with dashboard links

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║                    ListLift AI - API Key Setup                              ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${CYAN}This script will guide you through setting up all API keys needed for ListLift AI.${NC}"
echo -e "${CYAN}Each section will open the relevant dashboard and prompt for the required keys.${NC}"
echo ""

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to open URL
open_url() {
    local url="$1"
    if command_exists open; then
        open "$url" 2>/dev/null || echo "Please visit manually: $url"
    elif command_exists xdg-open; then
        xdg-open "$url" 2>/dev/null || echo "Please visit manually: $url"
    else
        echo "Please visit: $url"
    fi
}

# Function to prompt for API key
prompt_api_key() {
    local key_name="$1"
    local dashboard_url="$2"
    local description="$3"
    local key_format="$4"
    local current_value="${!key_name}"

    echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║                          $key_name${NC}"
    echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}$description${NC}"
    echo ""

    if [ -n "$key_format" ]; then
        echo -e "${PURPLE}Expected format: $key_format${NC}"
        echo ""
    fi

    if [ -n "$current_value" ] && [ "$current_value" != "your_$(echo $key_name | tr '[:upper:]' '[:lower:]')_api_key" ] && [ "$current_value" != "your_$(echo $key_name | tr '[:upper:]' '[:lower:]')_key" ]; then
        echo -e "${GREEN}✓ Current value: ${current_value:0:20}...${NC}"
        echo ""
        read -p "Keep current value? (y/N): " keep_current
        if [[ "$keep_current" =~ ^[Yy]$ ]]; then
            echo -e "${GREEN}✓ Keeping current $key_name${NC}"
            echo ""
            return 0
        fi
    fi

    echo -e "${BLUE}Opening dashboard: $dashboard_url${NC}"
    open_url "$dashboard_url"
    echo ""

    read -p "Enter your $key_name: " api_key

    if [ -z "$api_key" ]; then
        echo -e "${YELLOW}⚠ Skipping $key_name${NC}"
        echo ""
        return 1
    fi

    # Update the environment variable
    export "$key_name"="$api_key"

    # Update the .env file
    update_env_file "$key_name" "$api_key"

    echo -e "${GREEN}✓ $key_name configured successfully${NC}"
    echo ""
    return 0
}

# Function to update environment file
update_env_file() {
    local key_name="$1"
    local value="$2"

    # Create .env if it doesn't exist
    if [ ! -f ".env" ]; then
        touch .env
    fi

    if grep -q "^$key_name=" .env; then
        sed -i.bak "s/^$key_name=.*/$key_name=$value/" .env
    else
        echo "$key_name=$value" >> .env
    fi
}

# Function to generate secure secrets
generate_secret() {
    if command_exists openssl; then
        openssl rand -base64 32
    else
        # Fallback to /dev/urandom
        head -c 32 /dev/urandom | base64
    fi
}

# Load existing environment
if [ -f ".env" ]; then
    echo -e "${BLUE}Loading existing environment...${NC}"
    set -a
    source .env
    set +a
    echo -e "${GREEN}✓ Environment loaded${NC}"
    echo ""
fi

# =============================================================================
# CORE AI/LLM SERVICES (Required)
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                        CORE AI/LLM SERVICES (Required)                      ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Anthropic (Claude) - Required for code generation
prompt_api_key "ANTHROPIC_API_KEY" \
    "https://console.anthropic.com/" \
    "Anthropic Claude API key is REQUIRED for code generation. This is the primary AI service used by the system." \
    "sk-ant-api03-..."

# Groq - Fast AI inference
prompt_api_key "GROQ_API_KEY" \
    "https://console.groq.com/keys" \
    "Groq API key for fast AI inference. Used for quick responses and development." \
    "gsk_..."

# Google Gemini - AI text generation
prompt_api_key "GEMINI_API_KEY" \
    "https://aistudio.google.com/app/apikey" \
    "Google Gemini API key for AI text generation and analysis." \
    "AIza..."

# Together AI - Open-source models
prompt_api_key "TOGETHER_AI_API_KEY" \
    "https://api.together.xyz/settings/api-keys" \
    "Together AI API key for access to open-source models like Llama, Mistral, etc." \
    "..."

echo -e "${GREEN}✓ Core AI/LLM services configured${NC}"
echo ""

# =============================================================================
# IMAGE STORAGE SERVICES (At least one required)
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                      IMAGE STORAGE SERVICES (At least one required)         ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Cloudinary (Primary)
echo -e "${CYAN}Cloudinary is the primary image storage service.${NC}"
echo ""
prompt_api_key "CLOUDINARY_CLOUD_NAME" \
    "https://cloudinary.com/console" \
    "Cloudinary cloud name for your account." \
    "your-cloud-name"

prompt_api_key "CLOUDINARY_API_KEY" \
    "https://cloudinary.com/console" \
    "Cloudinary API key for authentication." \
    "123456789012345"

prompt_api_key "CLOUDINARY_API_SECRET" \
    "https://cloudinary.com/console" \
    "Cloudinary API secret for secure authentication." \
    "your-secret-key"

# ImageKit (Fallback)
echo -e "${CYAN}ImageKit is used as a fallback image storage service.${NC}"
echo ""
prompt_api_key "IMAGEKIT_PUBLIC_KEY" \
    "https://imagekit.io/dashboard/developer/api-keys" \
    "ImageKit public key for image storage fallback." \
    "public_..."

prompt_api_key "IMAGEKIT_PRIVATE_KEY" \
    "https://imagekit.io/dashboard/developer/api-keys" \
    "ImageKit private key for secure operations." \
    "private_..."

prompt_api_key "IMAGEKIT_URL_ENDPOINT" \
    "https://imagekit.io/dashboard/developer/api-keys" \
    "ImageKit URL endpoint for your account." \
    "https://ik.imagekit.io/your-id"

echo -e "${GREEN}✓ Image storage services configured${NC}"
echo ""

# =============================================================================
# VISION SERVICES (Optional but recommended)
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                        VISION SERVICES (Optional but recommended)           ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Google Cloud Vision
prompt_api_key "GOOGLE_CLOUD_PROJECT_ID" \
    "https://console.cloud.google.com/" \
    "Google Cloud Project ID for Vision API. Used for image analysis and object detection." \
    "your-project-id"

# Azure Computer Vision
prompt_api_key "AZURE_VISION_KEY" \
    "https://portal.azure.com/" \
    "Azure Computer Vision API key for image analysis services." \
    "your-azure-key"

# AWS Rekognition
prompt_api_key "AWS_ACCESS_KEY_ID" \
    "https://console.aws.amazon.com/iam/" \
    "AWS Access Key ID for Rekognition image analysis services." \
    "AKIA..."

prompt_api_key "AWS_SECRET_ACCESS_KEY" \
    "https://console.aws.amazon.com/iam/" \
    "AWS Secret Access Key for Rekognition services." \
    "your-secret-key"

echo -e "${GREEN}✓ Vision services configured${NC}"
echo ""

# =============================================================================
# MARKETPLACE APIS (Optional)
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                           MARKETPLACE APIS (Optional)                       ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# eBay
echo -e "${CYAN}eBay API for marketplace integration and listing management.${NC}"
echo ""
prompt_api_key "EBAY_APP_ID" \
    "https://developer.ebay.com/my/keys" \
    "eBay App ID for marketplace integration." \
    "YourAppId-..."

prompt_api_key "EBAY_CERT_ID" \
    "https://developer.ebay.com/my/keys" \
    "eBay Certificate ID for secure API access." \
    "YourCertId-..."

prompt_api_key "EBAY_DEV_ID" \
    "https://developer.ebay.com/my/keys" \
    "eBay Developer ID for API access." \
    "YourDevId-..."

# Facebook Marketplace
echo -e "${CYAN}Facebook Marketplace API for social commerce integration.${NC}"
echo ""
prompt_api_key "FACEBOOK_APP_ID" \
    "https://developers.facebook.com/apps/" \
    "Facebook App ID for marketplace integration." \
    "123456789012345"

prompt_api_key "FACEBOOK_APP_SECRET" \
    "https://developers.facebook.com/apps/" \
    "Facebook App Secret for secure API access." \
    "your-app-secret"

echo -e "${GREEN}✓ Marketplace APIs configured${NC}"
echo ""

# =============================================================================
# DATABASE & CACHE SERVICES
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                        DATABASE & CACHE SERVICES                            ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${CYAN}Choose your database setup:${NC}"
echo "1) Local Docker (recommended for development)"
echo "2) Neon (production cloud database)"
echo "3) Keep current configuration"
echo ""
read -p "Enter choice (1, 2, or 3): " db_choice

case $db_choice in
    1)
        echo -e "${GREEN}✓ Using local Docker database${NC}"
        update_env_file "DB_USER" "listlift"
        update_env_file "DB_HOST" "postgres"
        update_env_file "DB_NAME" "listlift_ai"
        update_env_file "DB_PASSWORD" "listlift123"
        update_env_file "DB_PORT" "5432"
        ;;
    2)
        prompt_api_key "DATABASE_URL" \
            "https://console.neon.tech/" \
            "Neon database connection string for production use." \
            "postgresql://user:password@host:port/database"
        ;;
    3)
        echo -e "${GREEN}✓ Keeping current database configuration${NC}"
        ;;
    *)
        echo -e "${YELLOW}⚠ Using default local Docker configuration${NC}"
        ;;
esac

# Redis Configuration
echo ""
echo -e "${CYAN}Choose your Redis setup:${NC}"
echo "1) Local Docker (recommended for development)"
echo "2) Upstash (production cloud Redis)"
echo "3) Keep current configuration"
echo ""
read -p "Enter choice (1, 2, or 3): " redis_choice

case $redis_choice in
    1)
        echo -e "${GREEN}✓ Using local Docker Redis${NC}"
        update_env_file "REDIS_URL" "redis://redis:6379"
        ;;
    2)
        prompt_api_key "REDIS_URL" \
            "https://console.upstash.com/" \
            "Upstash Redis connection string for production use." \
            "redis://user:password@host:port"
        ;;
    3)
        echo -e "${GREEN}✓ Keeping current Redis configuration${NC}"
        ;;
    *)
        echo -e "${YELLOW}⚠ Using default local Docker configuration${NC}"
        ;;
esac

echo -e "${GREEN}✓ Database & cache services configured${NC}"
echo ""

# =============================================================================
# MONITORING & ANALYTICS (Optional)
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                        MONITORING & ANALYTICS (Optional)                    ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Sentry
prompt_api_key "SENTRY_DSN" \
    "https://sentry.io/settings/projects/" \
    "Sentry DSN for error monitoring and performance tracking." \
    "https://..."

# Datadog
prompt_api_key "DATADOG_API_KEY" \
    "https://app.datadoghq.com/organization-settings/api-keys" \
    "Datadog API key for monitoring and analytics." \
    "your-datadog-key"

echo -e "${GREEN}✓ Monitoring & analytics configured${NC}"
echo ""

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                          SECURITY CONFIGURATION                             ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Generate secure secrets if not set
if [ -z "$JWT_SECRET" ] || [ "$JWT_SECRET" = "your_jwt_secret_key" ]; then
    JWT_SECRET=$(generate_secret)
    update_env_file "JWT_SECRET" "$JWT_SECRET"
    echo -e "${GREEN}✓ JWT secret generated${NC}"
fi

if [ -z "$ENCRYPTION_KEY" ] || [ "$ENCRYPTION_KEY" = "your_encryption_key" ]; then
    ENCRYPTION_KEY=$(generate_secret)
    update_env_file "ENCRYPTION_KEY" "$ENCRYPTION_KEY"
    echo -e "${GREEN}✓ Encryption key generated${NC}"
fi

echo -e "${GREEN}✓ Security configuration complete${NC}"
echo ""

# =============================================================================
# FINAL VALIDATION
# =============================================================================
echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${PURPLE}║                            FINAL VALIDATION                                 ║${NC}"
echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${BLUE}Checking service configurations...${NC}"

# Check AI/LLM services
ai_configured=false
if [ -n "$ANTHROPIC_API_KEY" ] && [ "$ANTHROPIC_API_KEY" != "your_anthropic_api_key" ]; then
    ai_configured=true
fi
if [ -n "$GROQ_API_KEY" ] && [ "$GROQ_API_KEY" != "your_groq_api_key" ]; then
    ai_configured=true
fi
if [ -n "$GEMINI_API_KEY" ] && [ "$GEMINI_API_KEY" != "your_gemini_api_key" ]; then
    ai_configured=true
fi

if [ "$ai_configured" = true ]; then
    echo -e "${GREEN}✓ AI/LLM services configured${NC}"
else
    echo -e "${RED}✗ No AI/LLM services configured${NC}"
fi

# Check image storage
storage_configured=false
if [ -n "$CLOUDINARY_CLOUD_NAME" ] && [ "$CLOUDINARY_CLOUD_NAME" != "your_cloudinary_cloud_name" ]; then
    storage_configured=true
fi
if [ -n "$IMAGEKIT_PUBLIC_KEY" ] && [ "$IMAGEKIT_PUBLIC_KEY" != "your_imagekit_public_key" ]; then
    storage_configured=true
fi

if [ "$storage_configured" = true ]; then
    echo -e "${GREEN}✓ Image storage configured${NC}"
else
    echo -e "${RED}✗ No image storage configured${NC}"
fi

# Check database
if [ -n "$DATABASE_URL" ] && [ "$DATABASE_URL" != "postgresql://user:password@host:port/database" ]; then
    echo -e "${GREEN}✓ Database configured (Cloud)${NC}"
elif [ -n "$DB_HOST" ] && [ "$DB_HOST" != "your_db_host" ]; then
    echo -e "${GREEN}✓ Database configured (Local Docker)${NC}"
else
    echo -e "${RED}✗ Database not configured${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                        API KEY SETUP COMPLETE!                              ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Environment file: .env${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo -e "  ${YELLOW}1. Start development:${NC} npm run dev"
echo -e "  ${YELLOW}2. Deploy agents:${NC} ./start-agents.sh"
echo -e "  ${YELLOW}3. Build complete system:${NC} ./run.sh"
echo ""
echo -e "${BLUE}Available commands:${NC}"
echo -e "  ${YELLOW}npm run dev${NC}     - Start development environment"
echo -e "  ${YELLOW}npm run build${NC}   - Build all packages"
echo -e "  ${YELLOW}./deploy.sh${NC}     - Deploy to production"
echo -e "  ${YELLOW}./setup-api-keys.sh${NC} - Re-run this setup"
echo ""
echo -e "${CYAN}💡 Tip: You can run this script again anytime to update your API keys!${NC}"
echo ""
