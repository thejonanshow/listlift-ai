#!/bin/bash
# Environment Setup and Validation Script
# This script ensures all required environment variables are properly configured

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Environment file to use
ENV_FILE=".env"
if [ ! -f "$ENV_FILE" ]; then
    ENV_FILE="env.development"
fi

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        ListLift AI - Environment Setup          ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Load existing environment if available
if [ -f "$ENV_FILE" ]; then
    echo -e "${BLUE}Loading environment from: $ENV_FILE${NC}"
    set -a
    source "$ENV_FILE"
    set +a
    echo -e "${GREEN}✓ Environment loaded${NC}"
    echo ""
fi

# Function to prompt for API key with dashboard opening
prompt_api_key() {
    local key_name="$1"
    local dashboard_url="$2"
    local description="$3"
    local current_value="${!key_name}"

    if [ -n "$current_value" ] && [ "$current_value" != "your_${key_name,,}_api_key" ] && [ "$current_value" != "your_${key_name,,}_key" ]; then
        echo -e "${GREEN}✓ $key_name is already configured${NC}"
        return 0
    fi

    echo -e "${YELLOW}╔═══════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║          $key_name REQUIRED                    ║${NC}"
    echo -e "${YELLOW}╚═══════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "$description"
    echo ""

    if [ -n "$dashboard_url" ]; then
        echo -e "${BLUE}Opening dashboard: $dashboard_url${NC}"
        if command -v open >/dev/null 2>&1; then
            open "$dashboard_url" 2>/dev/null || echo "Please visit manually: $dashboard_url"
        elif command -v xdg-open >/dev/null 2>&1; then
            xdg-open "$dashboard_url" 2>/dev/null || echo "Please visit manually: $dashboard_url"
        else
            echo "Please visit: $dashboard_url"
        fi
        echo ""
    fi

    read -p "Enter your $key_name: " api_key

    if [ -z "$api_key" ]; then
        echo -e "${RED}ERROR: No API key provided for $key_name${NC}"
        return 1
    fi

    # Update the environment variable
    export "$key_name"="$api_key"

    # Update the env file
    if [ -f "$ENV_FILE" ]; then
        # Replace the line in the env file
        if grep -q "^$key_name=" "$ENV_FILE"; then
            sed -i.bak "s/^$key_name=.*/$key_name=$api_key/" "$ENV_FILE"
        else
            echo "$key_name=$api_key" >> "$ENV_FILE"
        fi
    fi

    echo -e "${GREEN}✓ $key_name configured successfully${NC}"
    echo ""
    return 0
}

# Function to validate required environment variables
validate_env() {
    local missing_vars=()
    local required_vars=("$@")

    for var in "${required_vars[@]}"; do
        local value="${!var}"
        if [ -z "$value" ] || [ "$value" = "your_${var,,}_api_key" ] || [ "$value" = "your_${var,,}_key" ]; then
            missing_vars+=("$var")
        fi
    done

    if [ ${#missing_vars[@]} -eq 0 ]; then
        return 0
    else
        echo -e "${RED}Missing required environment variables: ${missing_vars[*]}${NC}"
        return 1
    fi
}

# Core system validation
echo -e "${BLUE}[1/6] Validating Core System Configuration${NC}"
core_vars=("NODE_ENV" "DB_USER" "DB_HOST" "DB_NAME" "DB_PASSWORD" "DB_PORT")
if ! validate_env "${core_vars[@]}"; then
    echo -e "${RED}Core system configuration is incomplete${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Core system configuration valid${NC}"
echo ""

# AI/LLM Service validation and setup
echo -e "${BLUE}[2/6] Setting up AI/LLM Services${NC}"

# Anthropic (Claude) - Required for code generation
prompt_api_key "ANTHROPIC_API_KEY" "https://console.anthropic.com/" "This system uses Claude AI to generate code. You need an Anthropic API key to proceed."

# Google Gemini
prompt_api_key "GEMINI_API_KEY" "https://aistudio.google.com/app/apikey" "Google Gemini API key for AI text generation."

# Groq
prompt_api_key "GROQ_API_KEY" "https://console.groq.com/keys" "Groq API key for fast AI inference."

# Together AI
prompt_api_key "TOGETHER_AI_API_KEY" "https://api.together.xyz/settings/api-keys" "Together AI API key for open-source model access."

echo -e "${GREEN}✓ AI/LLM services configured${NC}"
echo ""

# Vision Service validation and setup
echo -e "${BLUE}[3/6] Setting up Vision Services${NC}"

# Google Cloud Vision
prompt_api_key "GOOGLE_CLOUD_PROJECT_ID" "https://console.cloud.google.com/" "Google Cloud Project ID for Vision API."

# Azure Computer Vision
prompt_api_key "AZURE_VISION_KEY" "https://portal.azure.com/" "Azure Computer Vision API key."

echo -e "${GREEN}✓ Vision services configured${NC}"
echo ""

# Image Storage validation and setup
echo -e "${BLUE}[4/6] Setting up Image Storage${NC}"

# Cloudinary (Primary)
prompt_api_key "CLOUDINARY_CLOUD_NAME" "https://cloudinary.com/console" "Cloudinary cloud name for image storage."
prompt_api_key "CLOUDINARY_API_KEY" "https://cloudinary.com/console" "Cloudinary API key."
prompt_api_key "CLOUDINARY_API_SECRET" "https://cloudinary.com/console" "Cloudinary API secret."

# ImageKit (Fallback)
prompt_api_key "IMAGEKIT_PUBLIC_KEY" "https://imagekit.io/dashboard/developer/api-keys" "ImageKit public key for image storage fallback."
prompt_api_key "IMAGEKIT_PRIVATE_KEY" "https://imagekit.io/dashboard/developer/api-keys" "ImageKit private key."
prompt_api_key "IMAGEKIT_URL_ENDPOINT" "https://imagekit.io/dashboard/developer/api-keys" "ImageKit URL endpoint."

echo -e "${GREEN}✓ Image storage configured${NC}"
echo ""

# Marketplace API validation and setup
echo -e "${BLUE}[5/6] Setting up Marketplace APIs${NC}"

# eBay
prompt_api_key "EBAY_APP_ID" "https://developer.ebay.com/my/keys" "eBay App ID for marketplace integration."
prompt_api_key "EBAY_CERT_ID" "https://developer.ebay.com/my/keys" "eBay Certificate ID."

# Facebook Marketplace
prompt_api_key "FACEBOOK_APP_ID" "https://developers.facebook.com/apps/" "Facebook App ID for marketplace integration."
prompt_api_key "FACEBOOK_APP_SECRET" "https://developers.facebook.com/apps/" "Facebook App Secret."

echo -e "${GREEN}✓ Marketplace APIs configured${NC}"
echo ""

# Security and monitoring setup
echo -e "${BLUE}[6/6] Setting up Security & Monitoring${NC}"

# Generate secure secrets if not set
if [ -z "$JWT_SECRET" ] || [ "$JWT_SECRET" = "your_jwt_secret_key" ]; then
    JWT_SECRET=$(openssl rand -base64 32)
    echo "JWT_SECRET=$JWT_SECRET" >> "$ENV_FILE"
    echo -e "${GREEN}✓ JWT secret generated${NC}"
fi

if [ -z "$ENCRYPTION_KEY" ] || [ "$ENCRYPTION_KEY" = "your_encryption_key" ]; then
    ENCRYPTION_KEY=$(openssl rand -base64 32)
    echo "ENCRYPTION_KEY=$ENCRYPTION_KEY" >> "$ENV_FILE"
    echo -e "${GREEN}✓ Encryption key generated${NC}"
fi

# Optional monitoring services
prompt_api_key "SENTRY_DSN" "https://sentry.io/settings/projects/" "Sentry DSN for error monitoring (optional)."
prompt_api_key "DATADOG_API_KEY" "https://app.datadoghq.com/organization-settings/api-keys" "Datadog API key for monitoring (optional)."

echo -e "${GREEN}✓ Security & monitoring configured${NC}"
echo ""

# Final validation
echo -e "${BLUE}Final Environment Validation${NC}"
echo ""

# Check if all critical services have at least one provider configured
echo -e "${BLUE}Checking service configurations...${NC}"

# Check AI/LLM services
ai_configured=false
if [ -n "$ANTHROPIC_API_KEY" ] && [ "$ANTHROPIC_API_KEY" != "your_anthropic_api_key" ]; then
    ai_configured=true
fi
if [ -n "$GEMINI_API_KEY" ] && [ "$GEMINI_API_KEY" != "your_gemini_api_key" ]; then
    ai_configured=true
fi
if [ -n "$GROQ_API_KEY" ] && [ "$GROQ_API_KEY" != "your_groq_api_key" ]; then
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
if [ -n "$DB_HOST" ] && [ "$DB_HOST" != "your_db_host" ]; then
    echo -e "${GREEN}✓ Database configured${NC}"
else
    echo -e "${RED}✗ Database not configured${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║        Environment Setup Complete!              ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Environment file: $ENV_FILE${NC}"
echo -e "${BLUE}You can now run:${NC}"
echo -e "  ${YELLOW}npm run dev${NC}     - Start development environment"
echo -e "  ${YELLOW}./deploy.sh${NC}    - Deploy to production"
echo ""
