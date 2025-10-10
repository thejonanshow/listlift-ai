#!/bin/bash
# Comprehensive Environment Setup Script
# This script sets up the complete environment for ListLift AI

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║        ListLift AI - Environment Setup          ║${NC}"
echo -e "${BLUE}╚═══════════════════════════════════════════════════╝${NC}"
echo ""

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to prompt for API key with dashboard opening
prompt_api_key() {
    local key_name="$1"
    local dashboard_url="$2"
    local description="$3"
    local current_value="${!key_name}"

    if [ -n "$current_value" ] && [ "$current_value" != "your_$(echo $key_name | tr '[:upper:]' '[:lower:]')_api_key" ] && [ "$current_value" != "your_$(echo $key_name | tr '[:upper:]' '[:lower:]')_key" ]; then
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
        if command_exists open; then
            open "$dashboard_url" 2>/dev/null || echo "Please visit manually: $dashboard_url"
        elif command_exists xdg-open; then
            xdg-open "$dashboard_url" 2>/dev/null || echo "Please visit manually: $dashboard_url"
        else
            echo "Please visit: $dashboard_url"
        fi
        echo ""
    fi

    read -p "Enter your $key_name (or press ENTER to skip): " api_key

    if [ -z "$api_key" ]; then
        echo -e "${YELLOW}⚠ Skipping $key_name${NC}"
        return 1
    fi

    # Update the environment variable
    export "$key_name"="$api_key"

    # Update the env file
    update_env_file "$key_name" "$api_key"

    echo -e "${GREEN}✓ $key_name configured successfully${NC}"
    echo ""
    return 0
}

# Function to update environment file
update_env_file() {
    local key_name="$1"
    local value="$2"
    local env_file=".env"

    # Use env.development as fallback if .env doesn't exist
    if [ ! -f "$env_file" ]; then
        env_file="env.development"
    fi

    if [ -f "$env_file" ]; then
        # Replace the line in the env file
        if grep -q "^$key_name=" "$env_file"; then
            sed -i.bak "s/^$key_name=.*/$key_name=$value/" "$env_file"
        else
            echo "$key_name=$value" >> "$env_file"
        fi
    else
        # Create new .env file
        echo "$key_name=$value" > "$env_file"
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

# Load existing environment if available
ENV_FILE=".env"
if [ ! -f "$ENV_FILE" ]; then
    ENV_FILE="env.development"
fi

if [ -f "$ENV_FILE" ]; then
    echo -e "${BLUE}Loading environment from: $ENV_FILE${NC}"
    set -a
    source "$ENV_FILE"
    set +a
    echo -e "${GREEN}✓ Environment loaded${NC}"
    echo ""
fi

# Step 1: Core System Setup
echo -e "${BLUE}[1/7] Setting up Core System Configuration${NC}"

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

echo -e "${GREEN}✓ Core system configuration complete${NC}"
echo ""

# Step 2: AI/LLM Services
echo -e "${BLUE}[2/7] Setting up AI/LLM Services${NC}"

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

# Step 3: Vision Services
echo -e "${BLUE}[3/7] Setting up Vision Services${NC}"

# Google Cloud Vision
prompt_api_key "GOOGLE_CLOUD_PROJECT_ID" "https://console.cloud.google.com/" "Google Cloud Project ID for Vision API."

# Azure Computer Vision
prompt_api_key "AZURE_VISION_KEY" "https://portal.azure.com/" "Azure Computer Vision API key."

# AWS Rekognition
prompt_api_key "AWS_ACCESS_KEY_ID" "https://console.aws.amazon.com/iam/" "AWS Access Key ID for Rekognition."

echo -e "${GREEN}✓ Vision services configured${NC}"
echo ""

# Step 4: Image Storage
echo -e "${BLUE}[4/7] Setting up Image Storage${NC}"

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

# Step 5: Marketplace APIs
echo -e "${BLUE}[5/7] Setting up Marketplace APIs${NC}"

# eBay
prompt_api_key "EBAY_APP_ID" "https://developer.ebay.com/my/keys" "eBay App ID for marketplace integration."
prompt_api_key "EBAY_CERT_ID" "https://developer.ebay.com/my/keys" "eBay Certificate ID."

# Facebook Marketplace
prompt_api_key "FACEBOOK_APP_ID" "https://developers.facebook.com/apps/" "Facebook App ID for marketplace integration."
prompt_api_key "FACEBOOK_APP_SECRET" "https://developers.facebook.com/apps/" "Facebook App Secret."

echo -e "${GREEN}✓ Marketplace APIs configured${NC}"
echo ""

# Step 6: Database Configuration
echo -e "${BLUE}[6/7] Setting up Database Configuration${NC}"

# Check if using Neon (production) or local Docker
if [ -z "$DATABASE_URL" ] || [ "$DATABASE_URL" = "postgresql://user:password@host:port/database" ]; then
    echo -e "${YELLOW}Database Configuration${NC}"
    echo "Choose your database setup:"
    echo "1) Local Docker (recommended for development)"
    echo "2) Neon (production cloud database)"
    echo ""
    read -p "Enter choice (1 or 2): " db_choice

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
            prompt_api_key "DATABASE_URL" "https://console.neon.tech/" "Neon database connection string."
            ;;
        *)
            echo -e "${YELLOW}⚠ Using default local Docker configuration${NC}"
            ;;
    esac
else
    echo -e "${GREEN}✓ Database already configured${NC}"
fi

echo -e "${GREEN}✓ Database configuration complete${NC}"
echo ""

# Step 7: Optional Services
echo -e "${BLUE}[7/7] Setting up Optional Services${NC}"

# Monitoring services
prompt_api_key "SENTRY_DSN" "https://sentry.io/settings/projects/" "Sentry DSN for error monitoring (optional)."
prompt_api_key "DATADOG_API_KEY" "https://app.datadoghq.com/organization-settings/api-keys" "Datadog API key for monitoring (optional)."

# Development tools
prompt_api_key "RUNLOOP_API_KEY" "https://runloop.com/" "Runloop API key for agent orchestration (optional)."

echo -e "${GREEN}✓ Optional services configured${NC}"
echo ""

# Final validation and summary
echo -e "${BLUE}Final Environment Validation${NC}"
echo ""

# Check critical services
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
if [ -n "$DATABASE_URL" ] && [ "$DATABASE_URL" != "postgresql://user:password@host:port/database" ]; then
    echo -e "${GREEN}✓ Database configured (Neon)${NC}"
elif [ -n "$DB_HOST" ] && [ "$DB_HOST" != "your_db_host" ]; then
    echo -e "${GREEN}✓ Database configured (Local Docker)${NC}"
else
    echo -e "${RED}✗ Database not configured${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║        Environment Setup Complete!              ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Environment file: $ENV_FILE${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo -e "  ${YELLOW}1. Install dependencies:${NC} npm install"
echo -e "  ${YELLOW}2. Start development:${NC} npm run dev"
echo -e "  ${YELLOW}3. Or deploy:${NC} ./deploy.sh"
echo ""
echo -e "${BLUE}Available commands:${NC}"
echo -e "  ${YELLOW}npm run dev${NC}     - Start development environment"
echo -e "  ${YELLOW}npm run build${NC}   - Build all packages"
echo -e "  ${YELLOW}./deploy.sh${NC}     - Deploy to production"
echo -e "  ${YELLOW}./setup-environment.sh${NC} - Re-run this setup"
echo ""
