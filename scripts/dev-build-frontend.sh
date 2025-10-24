#!/bin/bash

# Local development build script for frontend applications
# This script builds frontends and copies them to Rails public directory for local development

set -e

echo "🚀 Building frontend applications for local development..."

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "📁 Project root: $PROJECT_ROOT"

# Create public directories if they don't exist
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/admin-dashboard"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/tenant-dashboard"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/hosted-chat"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/landing-page"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/tenant-creation"

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm install
npm run build
echo "✅ Admin Dashboard built successfully"

# Copy Admin Dashboard to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/admin-dashboard/"
echo "📁 Admin Dashboard copied to Rails public directory"

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm install
npm run build
echo "✅ Tenant Dashboard built successfully"

# Copy Tenant Dashboard to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/tenant-dashboard/"
echo "📁 Tenant Dashboard copied to Rails public directory"

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm install
npm run build
echo "✅ Hosted Chat built successfully"

# Copy Hosted Chat to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/hosted-chat/"
echo "📁 Hosted Chat copied to Rails public directory"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm install
npm run build
echo "✅ Landing Page built successfully"

# Copy Landing Page to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/landing-page/"
echo "📁 Landing Page copied to Rails public directory"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm install
npm run build
echo "✅ Tenant Creation built successfully"

# Copy Tenant Creation to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/tenant-creation/" 2>/dev/null || true
echo "📁 Tenant Creation copied to Rails public directory"

echo "🎉 All frontend applications built for local development!"
echo ""
echo "📋 Local development URLs:"
echo "  - Landing Page: http://localhost:3000"
echo "  - Create App: http://localhost:3000/create-app"
echo "  - Admin Dashboard: http://admin.localhost.localdomain:3000"
echo "  - Hosted Chat: http://demo.localhost.localdomain:3000/ask"
echo "  - Tenant Dashboard: http://demo.localhost.localdomain:3000/ask/manage"
echo "  - API Health: http://localhost:3000/api/v1/health"
