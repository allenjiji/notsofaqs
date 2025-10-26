#!/bin/bash

# Script to prepare frontend assets for Railway deployment
# This should be run locally before pushing to Railway

set -e

echo "🚀 Preparing frontend assets for Railway deployment..."

# Get the project root
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "📁 Project root: $PROJECT_ROOT"

# Get the Rails app directory
RAILS_DIR="$PROJECT_ROOT/apps/web-rails"
echo "📁 Rails directory: $RAILS_DIR"

# Build all frontend applications
echo "📦 Building all frontend applications..."

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci --production=false
npm run build
echo "✅ Admin Dashboard built successfully"

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci --production=false
npm run build
echo "✅ Tenant Dashboard built successfully"

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci --production=false
npm run build
echo "✅ Hosted Chat built successfully"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci --production=false
npm run build
echo "✅ Landing Page built successfully"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci --production=false
npm run build
echo "✅ Tenant Creation built successfully"

# Copy all built assets to Rails public directory
echo "📁 Copying all built assets to Rails public directory..."

# Clean existing public directories
rm -rf "$RAILS_DIR/public/admin-dashboard"
rm -rf "$RAILS_DIR/public/tenant-dashboard"
rm -rf "$RAILS_DIR/public/hosted-chat"
rm -rf "$RAILS_DIR/public/landing-page"
rm -rf "$RAILS_DIR/public/tenant-creation"

# Copy Admin Dashboard
echo "📁 Copying Admin Dashboard..."
mkdir -p "$RAILS_DIR/public/admin-dashboard"
cp -r "$PROJECT_ROOT/apps/admin-dashboard/dist"/* "$RAILS_DIR/public/admin-dashboard/"

# Copy Tenant Dashboard
echo "📁 Copying Tenant Dashboard..."
mkdir -p "$RAILS_DIR/public/tenant-dashboard"
cp -r "$PROJECT_ROOT/apps/tenant-dashboard/dist"/* "$RAILS_DIR/public/tenant-dashboard/"

# Copy Hosted Chat
echo "📁 Copying Hosted Chat..."
mkdir -p "$RAILS_DIR/public/hosted-chat"
cp -r "$PROJECT_ROOT/apps/hosted-chat/dist"/* "$RAILS_DIR/public/hosted-chat/"

# Copy Landing Page
echo "📁 Copying Landing Page..."
mkdir -p "$RAILS_DIR/public/landing-page"
cp -r "$PROJECT_ROOT/apps/landing-page/dist"/* "$RAILS_DIR/public/landing-page/"

# Copy Tenant Creation
echo "📁 Copying Tenant Creation..."
mkdir -p "$RAILS_DIR/public/tenant-creation"
cp -r "$PROJECT_ROOT/apps/tenant-creation/dist"/* "$RAILS_DIR/public/tenant-creation/"

echo "🎉 All frontend assets prepared for Railway deployment!"
echo "📝 Next steps:"
echo "   1. Commit the changes: git add apps/web-rails/public/"
echo "   2. Push to Railway: git push origin main"
echo "   3. The assets will be available in production"
