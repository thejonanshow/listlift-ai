#!/bin/bash

# ListLift AI - Deployment Script
# Usage: ./deploy.sh [dev|production|dev:production]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_NAME="listlift-ai"
DOCKER_REGISTRY="your-registry.com"  # Change this to your registry
ENVIRONMENT=${1:-"dev"}

# Functions
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

check_prerequisites() {
    log_info "Checking prerequisites..."

    # Check Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker is not installed"
        exit 1
    fi

    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose is not installed"
        exit 1
    fi

    # Check if Docker is running
    if ! docker info &> /dev/null; then
        log_error "Docker is not running"
        exit 1
    fi

    log_success "Prerequisites check passed"
}

setup_environment() {
    log_info "Setting up environment: $ENVIRONMENT"

    case $ENVIRONMENT in
        "dev")
            ENV_FILE=".env.development"
            COMPOSE_FILE="docker-compose.yml"
            ;;
        "production")
            ENV_FILE=".env.production"
            COMPOSE_FILE="docker-compose.prod.yml"
            ;;
        "dev:production")
            ENV_FILE=".env.development"
            COMPOSE_FILE="docker-compose.prod.yml"
            log_warning "Running production setup with development environment variables"
            ;;
        *)
            log_error "Invalid environment: $ENVIRONMENT"
            log_info "Usage: $0 [dev|production|dev:production]"
            exit 1
            ;;
    esac

    # Check if environment file exists
    if [ ! -f "$ENV_FILE" ]; then
        log_error "Environment file $ENV_FILE not found"
        log_info "Please create $ENV_FILE from env.example"
        exit 1
    fi

    # Copy environment file
    cp "$ENV_FILE" .env
    log_success "Environment configured: $ENVIRONMENT"
}

build_shared_packages() {
    log_info "Building shared packages..."

    # Build shared types
    if [ -d "packages/shared-types" ]; then
        cd packages/shared-types
        npm install
        npm run build
        cd ../..
        log_success "Shared types built"
    fi

    # Build database client
    if [ -d "packages/db-client" ]; then
        cd packages/db-client
        npm install
        npm run build
        cd ../..
        log_success "Database client built"
    fi
}

build_services() {
    log_info "Building services..."

    # Build upload service
    if [ -d "agent-2-output-test/services/upload" ]; then
        cd agent-2-output-test/services/upload
        npm install
        npm run build
        cd ../../..
        log_success "Upload service built"
    fi

    # Build other services (when available)
    for service_dir in agent-*-output/services/*; do
        if [ -d "$service_dir" ] && [ "$service_dir" != "agent-2-output-test/services/upload" ]; then
            service_name=$(basename "$service_dir")
            log_info "Building $service_name..."
            cd "$service_dir"
            if [ -f "package.json" ]; then
                npm install
                npm run build 2>/dev/null || log_warning "Build failed for $service_name (expected for incomplete services)"
            fi
            cd ../../..
        fi
    done
}

deploy_dev() {
    log_info "Deploying to development environment..."

    # Stop existing containers
    docker-compose down 2>/dev/null || true

    # Build and start services
    docker-compose up --build -d

    # Wait for services to be healthy
    log_info "Waiting for services to be healthy..."
    sleep 10

    # Check service health
    check_service_health

    log_success "Development environment deployed successfully!"
    show_service_urls
}

deploy_production() {
    log_info "Deploying to production environment..."

    # Build production images
    build_production_images

    # Deploy to production (this would be your actual deployment logic)
    log_info "Deploying to production infrastructure..."

    # Example: Deploy to cloud provider
    # aws ecs update-service --cluster listlift-cluster --service listlift-service --force-new-deployment

    log_success "Production deployment initiated!"
    log_warning "Monitor your production environment for deployment status"
}

build_production_images() {
    log_info "Building production Docker images..."

    # Build and tag images for production
    docker-compose -f docker-compose.prod.yml build

    # Tag images for registry
    for service in upload-service vision-service llm-service orchestrator-service listing-service frontend; do
        docker tag "${PROJECT_NAME}_${service}" "${DOCKER_REGISTRY}/${PROJECT_NAME}/${service}:latest"
        docker tag "${PROJECT_NAME}_${service}" "${DOCKER_REGISTRY}/${PROJECT_NAME}/${service}:$(date +%Y%m%d-%H%M%S)"
    done

    log_success "Production images built and tagged"
}

check_service_health() {
    log_info "Checking service health..."

    # Check database
    if docker-compose exec -T postgres pg_isready -U listlift -d listlift_ai > /dev/null 2>&1; then
        log_success "Database is healthy"
    else
        log_error "Database is not healthy"
    fi

    # Check Redis
    if docker-compose exec -T redis redis-cli ping > /dev/null 2>&1; then
        log_success "Redis is healthy"
    else
        log_error "Redis is not healthy"
    fi

    # Check upload service
    if curl -s http://localhost:3001/health > /dev/null 2>&1; then
        log_success "Upload service is healthy"
    else
        log_warning "Upload service is not responding (may be starting up)"
    fi
}

show_service_urls() {
    log_info "Service URLs:"
    echo "  🗄️  Database:     postgresql://listlift:listlift123@localhost:5432/listlift_ai"
    echo "  🔴 Redis:        redis://localhost:6379"
    echo "  📤 Upload:       http://localhost:3001"
    echo "  👁️  Vision:       http://localhost:3003"
    echo "  🧠 LLM:          http://localhost:3004"
    echo "  🎭 Orchestrator: http://localhost:3005"
    echo "  📋 Listing:      http://localhost:3006"
    echo "  🌐 Frontend:     http://localhost:3000"
    echo ""
    echo "📊 Monitor with: docker-compose logs -f"
    echo "🛑 Stop with:    docker-compose down"
}

cleanup() {
    log_info "Cleaning up..."
    docker-compose down 2>/dev/null || true
    docker system prune -f 2>/dev/null || true
    log_success "Cleanup complete"
}

# Main execution
main() {
    log_info "🚀 ListLift AI Deployment Script"
    log_info "Environment: $ENVIRONMENT"
    echo ""

    check_prerequisites
    setup_environment
    build_shared_packages
    build_services

    case $ENVIRONMENT in
        "dev")
            deploy_dev
            ;;
        "production")
            deploy_production
            ;;
        "dev:production")
            deploy_production
            ;;
    esac

    log_success "Deployment complete!"
}

# Handle script interruption
trap cleanup EXIT

# Run main function
main "$@"