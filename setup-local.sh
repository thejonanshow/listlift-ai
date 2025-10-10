#!/bin/bash

# ListLift AI - Local Development Setup
echo "🚀 Setting up ListLift AI for local development..."

# Check if PostgreSQL is running
if ! pg_isready -q; then
    echo "❌ PostgreSQL is not running. Please start it first:"
    echo "   brew services start postgresql@15"
    echo "   or"
    echo "   pg_ctl -D /opt/homebrew/var/postgresql@15 start"
    exit 1
fi

# Create database
echo "📦 Creating database..."
createdb listlift_ai 2>/dev/null || echo "Database already exists"

# Run schema
echo "🏗️  Setting up database schema..."
psql -d listlift_ai -f agent-1-output/services/database/schema.sql

# Run migrations
echo "🔄 Running migrations..."
psql -d listlift_ai -f agent-1-output/services/database/migrations/001_initial.sql

# Seed data
echo "🌱 Seeding database..."
psql -d listlift_ai -f agent-1-output/services/database/seed.sql

echo "✅ Database setup complete!"
echo ""
echo "Database: listlift_ai"
echo "Host: localhost"
echo "Port: 5432"
echo "User: $(whoami)"