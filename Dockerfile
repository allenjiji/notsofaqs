# =============================================================================
# Optimized Multi-Stage Dockerfile for NotSoFAQs
# Builds all frontend apps in parallel, then creates final Rails image
# =============================================================================

# =============================================================================
# Stage 1: Build Admin Dashboard
# =============================================================================
FROM node:20-slim AS admin-dashboard-builder

WORKDIR /build
COPY apps/admin-dashboard/package*.json ./
RUN npm ci --production=false

COPY apps/admin-dashboard ./
RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 2: Build Tenant Dashboard
# =============================================================================
FROM node:20-slim AS tenant-dashboard-builder

WORKDIR /build
COPY apps/tenant-dashboard/package*.json ./
RUN npm ci --production=false

COPY apps/tenant-dashboard ./
RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 3: Build Hosted Chat
# =============================================================================
FROM node:20-slim AS hosted-chat-builder

WORKDIR /build
COPY apps/hosted-chat/package*.json ./
RUN npm ci --production=false

COPY apps/hosted-chat ./
RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 4: Build Landing Page
# =============================================================================
FROM node:20-slim AS landing-page-builder

WORKDIR /build
COPY apps/landing-page/package*.json ./
RUN npm ci --production=false

COPY apps/landing-page ./
RUN NODE_ENV=production npm run build

# Debug: List what was built
RUN echo "=== Landing Page Build Output ===" && \
    ls -la dist/ && \
    echo "=== Contents of dist ===" && \
    find dist/ -type f

# =============================================================================
# Stage 5: Build Tenant Creation
# =============================================================================
FROM node:20-slim AS tenant-creation-builder

WORKDIR /build
COPY apps/tenant-creation/package*.json ./
RUN npm ci --production=false

COPY apps/tenant-creation ./
RUN NODE_ENV=production npm run build

# =============================================================================
# Final Stage: Rails Application with All Frontend Assets
# =============================================================================
FROM ruby:3.3.0-slim

# Install system dependencies
RUN apt-get update -y && \
    apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    libvips-dev \
    curl \
    git && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy Gemfile and install gems (with layer caching)
COPY apps/web-rails/Gemfile apps/web-rails/Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

# Copy Rails application code
COPY apps/web-rails ./

# Copy built frontend assets from all builder stages
COPY --from=admin-dashboard-builder /build/dist ./public/admin-dashboard
COPY --from=tenant-dashboard-builder /build/dist ./public/tenant-dashboard
COPY --from=hosted-chat-builder /build/dist ./public/hosted-chat
COPY --from=landing-page-builder /build/dist ./public/landing-page
COPY --from=tenant-creation-builder /build/dist ./public/tenant-creation

# Debug: List what was copied
RUN echo "=== Frontend assets copied ===" && \
    ls -la public/ && \
    echo "=== Admin Dashboard ===" && \
    ls -la public/admin-dashboard/ && \
    echo "=== Landing Page ===" && \
    ls -la public/landing-page/ && \
    echo "=== Tenant Dashboard ===" && \
    ls -la public/tenant-dashboard/

# Precompile bootsnap for faster boot times
RUN bundle exec bootsnap precompile --gemfile app/ lib/

# Expose port
EXPOSE 3000

# Start the server
CMD ["./start.sh"]
