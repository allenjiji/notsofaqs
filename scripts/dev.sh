#!/bin/bash

# Development script for NotSoFAQs
set -e

echo "🚀 Starting NotSoFAQs development environment..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

# Start all services
echo "📦 Starting Docker services..."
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
    exit 1
fi

# Check Rails API
if curl -f http://localhost:3000/api/v1/tenants/demo/validate?pubkey=pub_demo > /dev/null 2>&1; then
    echo "✅ Rails API is ready"
else
    echo "❌ Rails API is not ready"
fi

# Check AI API
if curl -f http://localhost:8000/health > /dev/null 2>&1; then
    echo "✅ AI API is ready"
else
    echo "❌ AI API is not ready"
fi

# Check Qdrant
if curl -f http://localhost:6333/health > /dev/null 2>&1; then
    echo "✅ Qdrant is ready"
else
    echo "❌ Qdrant is not ready"
fi

# Check hosted chat
if curl -f http://localhost:5173 > /dev/null 2>&1; then
    echo "✅ Hosted chat is ready"
else
    echo "❌ Hosted chat is not ready"
fi

echo ""
echo "🎉 Development environment is ready!"
echo ""
echo "📱 Access your applications:"
echo "   • Hosted Chat: http://localhost:5173"
echo "   • Rails API:   http://localhost:3000"
echo "   • AI API:      http://localhost:8000"
echo "   • Qdrant:      http://localhost:6333"
echo ""
echo "🧪 Test URLs:"
echo "   • Demo tenant: http://localhost:5173?tenant=demo&pubkey=pub_demo"
echo "   • Sample tenant: http://localhost:5173?tenant=sample&pubkey=pub_sample"
echo "   • Mock mode: http://localhost:5173?mock=1"
echo ""
echo "📊 View logs:"
echo "   • All services: docker-compose logs -f"
echo "   • Hosted chat: docker-compose logs -f hosted-chat"
echo "   • Rails API: docker-compose logs -f rails"
echo ""
echo "🛑 Stop services: docker-compose down"
