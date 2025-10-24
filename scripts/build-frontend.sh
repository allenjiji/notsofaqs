#!/bin/bash

# Build script to compile frontend applications and copy them to Rails public directory
# This script should be run before deploying to production

set -e

echo "🚀 Building frontend applications for production..."

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Create public directories if they don't exist
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/admin-dashboard"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/tenant-dashboard"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/hosted-chat"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/landing-page"
mkdir -p "$PROJECT_ROOT/apps/web-rails/public/tenant-creation"

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci
npm run build
echo "✅ Admin Dashboard built successfully"

# Copy Admin Dashboard to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/admin-dashboard/"
echo "📁 Admin Dashboard copied to Rails public directory"

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci
npm run build
echo "✅ Tenant Dashboard built successfully"

# Copy Tenant Dashboard to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/tenant-dashboard/"
echo "📁 Tenant Dashboard copied to Rails public directory"

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci
npm run build
echo "✅ Hosted Chat built successfully"

# Copy Hosted Chat to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/hosted-chat/"
echo "📁 Hosted Chat copied to Rails public directory"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci
npm run build
echo "✅ Landing Page built successfully"

# Copy Landing Page to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/landing-page/"
echo "📁 Landing Page copied to Rails public directory"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci
npm run build
echo "✅ Tenant Creation built successfully"

# Copy Tenant Creation to Rails public directory
cp -r dist/* "$PROJECT_ROOT/apps/web-rails/public/tenant-creation/"
echo "📁 Tenant Creation copied to Rails public directory"

echo "🎉 All frontend applications built and deployed successfully!"
echo ""
echo "📋 Next steps:"
echo "1. Deploy your Rails application to Railway"
echo "2. Configure your DNS to point to Railway"
echo "3. Test the subdomain routing:"
echo "   - tenant.getaskaway.com/ask → Hosted Chat"
echo "   - tenant.getaskaway.com/ask/manage → Tenant Dashboard"
echo "   - admin.getaskaway.com → Admin Dashboard"
