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

# Create public directories if they don't exist
mkdir -p "$RAILS_DIR/public/admin-dashboard"
mkdir -p "$RAILS_DIR/public/tenant-dashboard"
mkdir -p "$RAILS_DIR/public/hosted-chat"
mkdir -p "$RAILS_DIR/public/landing-page"
mkdir -p "$RAILS_DIR/public/tenant-creation"

# Clean existing assets to prevent conflicts
echo "🧹 Cleaning existing assets..."
rm -rf "$RAILS_DIR/public/admin-dashboard/assets"
rm -rf "$RAILS_DIR/public/tenant-dashboard/assets"
rm -rf "$RAILS_DIR/public/hosted-chat/assets"
rm -rf "$RAILS_DIR/public/landing-page/assets"
rm -rf "$RAILS_DIR/public/tenant-creation/assets"

# Build Admin Dashboard
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci --production=false
npm run build
echo "✅ Admin Dashboard built successfully"

# Copy Admin Dashboard to Rails public directory
cp -r dist/* "$RAILS_DIR/public/admin-dashboard/"
echo "📁 Admin Dashboard copied to Rails public directory"

# Verify Admin Dashboard assets
if [ -d "$RAILS_DIR/public/admin-dashboard/assets" ]; then
  echo "✅ Admin Dashboard assets verified"
else
  echo "❌ Admin Dashboard assets not found!"
  exit 1
fi

# Build Tenant Dashboard
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci --production=false
npm run build
echo "✅ Tenant Dashboard built successfully"

# Copy Tenant Dashboard to Rails public directory
cp -r dist/* "$RAILS_DIR/public/tenant-dashboard/"
echo "📁 Tenant Dashboard copied to Rails public directory"

# Verify Tenant Dashboard assets
if [ -d "$RAILS_DIR/public/tenant-dashboard/assets" ]; then
  echo "✅ Tenant Dashboard assets verified"
else
  echo "❌ Tenant Dashboard assets not found!"
  exit 1
fi

# Build Hosted Chat
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci --production=false
npm run build
echo "✅ Hosted Chat built successfully"

# Copy Hosted Chat to Rails public directory
cp -r dist/* "$RAILS_DIR/public/hosted-chat/"
echo "📁 Hosted Chat copied to Rails public directory"

# Build Landing Page
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci --production=false
npm run build
echo "✅ Landing Page built successfully"

# Copy Landing Page to Rails public directory
cp -r dist/* "$RAILS_DIR/public/landing-page/"
echo "📁 Landing Page copied to Rails public directory"

# Build Tenant Creation
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci --production=false
npm run build
echo "✅ Tenant Creation built successfully"

# Copy Tenant Creation to Rails public directory
cp -r dist/* "$RAILS_DIR/public/tenant-creation/"
echo "📁 Tenant Creation copied to Rails public directory"

# Final verification
echo "🔍 Final verification of all assets..."
for app in admin-dashboard tenant-dashboard hosted-chat landing-page tenant-creation; do
  if [ -d "$RAILS_DIR/public/$app/assets" ]; then
    asset_count=$(find "$RAILS_DIR/public/$app/assets" -type f | wc -l)
    echo "✅ $app: $asset_count assets found"
  else
    echo "❌ $app: No assets directory found!"
    exit 1
  fi
done

echo "🎉 All frontend applications built and deployed successfully!"
