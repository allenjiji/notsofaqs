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

# Build Admin Dashboard (outputs directly to Rails public directory)
echo "📦 Building Admin Dashboard..."
cd "$PROJECT_ROOT/apps/admin-dashboard"
npm ci --production=false
npm run build
echo "✅ Admin Dashboard built successfully"

# Build Tenant Dashboard (outputs directly to Rails public directory)
echo "📦 Building Tenant Dashboard..."
cd "$PROJECT_ROOT/apps/tenant-dashboard"
npm ci --production=false
npm run build
echo "✅ Tenant Dashboard built successfully"

# Build Hosted Chat (outputs directly to Rails public directory)
echo "📦 Building Hosted Chat..."
cd "$PROJECT_ROOT/apps/hosted-chat"
npm ci --production=false
npm run build
echo "✅ Hosted Chat built successfully"

# Build Landing Page (outputs directly to Rails public directory)
echo "📦 Building Landing Page..."
cd "$PROJECT_ROOT/apps/landing-page"
npm ci --production=false
npm run build
echo "✅ Landing Page built successfully"

# Build Tenant Creation (outputs directly to Rails public directory)
echo "📦 Building Tenant Creation..."
cd "$PROJECT_ROOT/apps/tenant-creation"
npm ci --production=false
npm run build
echo "✅ Tenant Creation built successfully"

echo "🎉 All frontend applications built and deployed successfully!"
