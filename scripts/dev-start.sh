#!/bin/bash

# Local development startup script
# This script starts the entire development environment

set -e

echo "🚀 Starting NotSoFAQs local development environment..."

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "📁 Project root: $PROJECT_ROOT"

# Check if .env file exists
if [ ! -f "$PROJECT_ROOT/.env" ]; then
    echo "❌ .env file not found. Please create one from .env.example"
    exit 1
fi

# Build frontend applications first
echo "📦 Building frontend applications..."
"$PROJECT_ROOT/scripts/dev-build-frontend.sh"

# Start Docker services
echo "🐳 Starting Docker services..."
cd "$PROJECT_ROOT"
docker-compose up -d

# Wait for services to be healthy
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check service health
echo "🔍 Checking service health..."

# Check database
if docker-compose exec -T db pg_isready -U postgres > /dev/null 2>&1; then
    echo "✅ Database is ready"
else
    echo "❌ Database is not ready"
fi

# Check Qdrant
if curl -s http://localhost:6333/healthz > /dev/null 2>&1; then
    echo "✅ Qdrant is ready"
else
    echo "❌ Qdrant is not ready"
fi

# Check AI API
if curl -s http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ AI API is ready"
else
    echo "❌ AI API is not ready"
fi

# Check Rails API
if curl -s http://localhost:3000/api/v1/health > /dev/null 2>&1; then
    echo "✅ Rails API is ready"
else
    echo "❌ Rails API is not ready"
fi

echo ""
echo "🎉 Development environment is ready!"
echo ""
echo "📋 Available URLs:"
echo "  - Admin Dashboard: http://admin.localhost.localdomain:3000"
echo "  - Hosted Chat: http://demo.localhost.localdomain:3000/ask"
echo "  - Tenant Dashboard: http://demo.localhost.localdomain:3000/ask/manage"
echo "  - API Health: http://localhost:3000/api/v1/health"
echo "  - Qdrant UI: http://localhost:6333/dashboard"
echo ""
echo "🔧 Useful commands:"
echo "  - View logs: docker-compose logs -f"
echo "  - Stop services: docker-compose down"
echo "  - Rebuild frontends: ./scripts/dev-build-frontend.sh"
echo "  - Rails console: docker-compose exec rails bin/rails console"
