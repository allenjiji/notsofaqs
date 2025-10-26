#!/bin/bash

# Railway build script for frontend applications
# This script runs during Railway deployment

set -e

echo "🚀 Building frontend applications for Railway deployment..."

# Get the Rails app directory
RAILS_DIR="$(pwd)"
PROJECT_ROOT="$(dirname "$(dirname "$RAILS_DIR")")"

echo "📁 Rails directory: $RAILS_DIR"
echo "📁 Project root: $PROJECT_ROOT"

# Verify the paths exist
echo "📁 Checking if frontend apps exist:"
ls -la "$PROJECT_ROOT/apps/" 2>/dev/null || echo "❌ apps directory not found at $PROJECT_ROOT/apps/"
ls -la "$RAILS_DIR/public/" 2>/dev/null || echo "❌ public directory not found at $RAILS_DIR/public/"

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci --production=false
npm run build
echo "✅ Admin Dashboard built successfully"

# Copy Admin Dashboard to Rails public directory
echo "📁 Copying Admin Dashboard to Rails public directory..."
cp -r dist/* "$RAILS_DIR/public/admin-dashboard/"
echo "📁 Admin Dashboard copied to Rails public directory"

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci --production=false
npm run build
echo "✅ Tenant Dashboard built successfully"

# Copy Tenant Dashboard to Rails public directory
echo "📁 Copying Tenant Dashboard to Rails public directory..."
cp -r dist/* "$RAILS_DIR/public/tenant-dashboard/"
echo "📁 Tenant Dashboard copied to Rails public directory"

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci --production=false
npm run build
echo "✅ Hosted Chat built successfully"

# Copy Hosted Chat to Rails public directory
echo "📁 Copying Hosted Chat to Rails public directory..."
cp -r dist/* "$RAILS_DIR/public/hosted-chat/"
echo "📁 Hosted Chat copied to Rails public directory"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci --production=false
npm run build
echo "✅ Landing Page built successfully"

# Copy Landing Page to Rails public directory
echo "📁 Copying Landing Page to Rails public directory..."
cp -r dist/* "$RAILS_DIR/public/landing-page/"
echo "📁 Landing Page copied to Rails public directory"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci --production=false
npm run build
echo "✅ Tenant Creation built successfully"

# Copy Tenant Creation to Rails public directory
echo "📁 Copying Tenant Creation to Rails public directory..."
cp -r dist/* "$RAILS_DIR/public/tenant-creation/"
echo "📁 Tenant Creation copied to Rails public directory"

echo "🎉 All frontend applications built and deployed successfully!"
