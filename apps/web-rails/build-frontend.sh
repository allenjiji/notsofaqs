#!/bin/bash

# Railway build script for frontend applications
# This script runs during Railway deployment

set -e

echo "🚀 Building frontend applications for Railway deployment..."

# Get the Rails app directory
RAILS_DIR="$(pwd)"
echo "📁 Rails directory: $RAILS_DIR"

# Check if we're in Railway environment (no apps directory available)
if [ ! -d "../apps" ] && [ ! -d "apps" ] && [ ! -d "../../apps" ]; then
  echo "📦 Railway environment detected - frontend apps not available"
  echo "📦 Frontend assets should be pre-built and committed to Git"
  echo "📦 Checking if assets exist in public directory..."

  # Check if assets exist
  if [ -d "public/admin-dashboard" ] && [ -d "public/tenant-dashboard" ] && [ -d "public/hosted-chat" ] && [ -d "public/landing-page" ] && [ -d "public/tenant-creation" ]; then
    echo "✅ Frontend assets found in public directory"
    echo "✅ Skipping frontend build process"
    exit 0
  else
    echo "❌ Frontend assets not found in public directory"
    echo "❌ Please run 'scripts/prepare-railway-assets.sh' locally before deploying"
    exit 1
  fi
fi

# Find the apps directory - try different possible locations
if [ -d "../apps" ]; then
  PROJECT_ROOT="$(dirname "$RAILS_DIR")"
  echo "📁 Found apps directory at: $PROJECT_ROOT/apps"
elif [ -d "apps" ]; then
  PROJECT_ROOT="$RAILS_DIR"
  echo "📁 Found apps directory at: $PROJECT_ROOT/apps"
elif [ -d "../../apps" ]; then
  PROJECT_ROOT="$(dirname "$(dirname "$RAILS_DIR")")"
  echo "📁 Found apps directory at: $PROJECT_ROOT/apps"
else
  echo "❌ Could not find apps directory. Tried:"
  echo "   - ../apps (relative to Rails dir)"
  echo "   - apps (inside Rails dir)"
  echo "   - ../../apps (two levels up)"
  echo "   - Current directory contents:"
  ls -la
  echo "   - Parent directory contents:"
  ls -la ../
  echo "   - Grandparent directory contents:"
  ls -la ../../
  exit 1
fi

# Verify the paths exist
echo "📁 Checking if frontend apps exist:"
ls -la "$PROJECT_ROOT/apps/" 2>/dev/null || echo "❌ apps directory not found at $PROJECT_ROOT/apps/"
ls -la "$RAILS_DIR/public/" 2>/dev/null || echo "❌ public directory not found at $RAILS_DIR/public/"

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci --production=false
NODE_ENV=production npm run build
echo "✅ Admin Dashboard built successfully"

# Copy Admin Dashboard to Rails public directory
echo "📁 Copying Admin Dashboard to Rails public directory..."
echo "📁 Source dist contents:"
ls -la dist/ || echo "❌ dist directory not found"
echo "📁 Target directory: $RAILS_DIR/public/admin-dashboard/"
mkdir -p "$RAILS_DIR/public/admin-dashboard"
cp -r dist/* "$RAILS_DIR/public/admin-dashboard/"
echo "📁 Admin Dashboard copied to Rails public directory"
echo "📁 Final admin-dashboard contents:"
ls -la "$RAILS_DIR/public/admin-dashboard/" || echo "❌ Failed to list admin-dashboard contents"
echo "📁 Final admin-dashboard assets:"
ls -la "$RAILS_DIR/public/admin-dashboard/assets/" || echo "❌ No assets directory found"

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci --production=false
NODE_ENV=production npm run build
echo "✅ Tenant Dashboard built successfully"

# Copy Tenant Dashboard to Rails public directory
echo "📁 Copying Tenant Dashboard to Rails public directory..."
mkdir -p "$RAILS_DIR/public/tenant-dashboard"
cp -r dist/* "$RAILS_DIR/public/tenant-dashboard/"
echo "📁 Tenant Dashboard copied to Rails public directory"

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci --production=false
NODE_ENV=production npm run build
echo "✅ Hosted Chat built successfully"

# Copy Hosted Chat to Rails public directory
echo "📁 Copying Hosted Chat to Rails public directory..."
mkdir -p "$RAILS_DIR/public/hosted-chat"
cp -r dist/* "$RAILS_DIR/public/hosted-chat/"
echo "📁 Hosted Chat copied to Rails public directory"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci --production=false
NODE_ENV=production npm run build
echo "✅ Landing Page built successfully"

# Copy Landing Page to Rails public directory
echo "📁 Copying Landing Page to Rails public directory..."
mkdir -p "$RAILS_DIR/public/landing-page"
cp -r dist/* "$RAILS_DIR/public/landing-page/"
echo "📁 Landing Page copied to Rails public directory"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci --production=false
NODE_ENV=production npm run build
echo "✅ Tenant Creation built successfully"

# Copy Tenant Creation to Rails public directory
echo "📁 Copying Tenant Creation to Rails public directory..."
mkdir -p "$RAILS_DIR/public/tenant-creation"
cp -r dist/* "$RAILS_DIR/public/tenant-creation/"
echo "📁 Tenant Creation copied to Rails public directory"

echo "🎉 All frontend applications built and deployed successfully!"
