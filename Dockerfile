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

# Set Auth0 environment variables for the build
ARG AUTH0_DOMAIN
ARG AUTH0_CLIENT_ID
ARG AUTH0_AUDIENCE
ENV VITE_AUTH0_DOMAIN=$AUTH0_DOMAIN
ENV VITE_AUTH0_CLIENT_ID=$AUTH0_CLIENT_ID
ENV VITE_AUTH0_AUDIENCE=$AUTH0_AUDIENCE

RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 2: Build Tenant Dashboard
# =============================================================================
FROM node:20-slim AS tenant-dashboard-builder

WORKDIR /build
COPY apps/tenant-dashboard/package*.json ./
RUN npm ci --production=false

COPY apps/tenant-dashboard ./

# Set Auth0 environment variables for the build
ARG AUTH0_DOMAIN
ARG AUTH0_CLIENT_ID
ARG AUTH0_AUDIENCE
ENV VITE_AUTH0_DOMAIN=$AUTH0_DOMAIN
ENV VITE_AUTH0_CLIENT_ID=$AUTH0_CLIENT_ID
ENV VITE_AUTH0_AUDIENCE=$AUTH0_AUDIENCE

ARG NEETOFORM_WEBHOOK_SECRET
ENV VITE_NEETOFORM_WEBHOOK_SECRET=$NEETOFORM_WEBHOOK_SECRET

RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 3: Build Hosted Chat
# =============================================================================
FROM node:20-slim AS hosted-chat-builder

WORKDIR /build
COPY apps/hosted-chat/package*.json ./
RUN npm ci --production=false

COPY apps/hosted-chat ./

# Set Auth0 environment variables for the build
ARG AUTH0_DOMAIN
ARG AUTH0_CLIENT_ID
ARG AUTH0_AUDIENCE
ENV VITE_AUTH0_DOMAIN=$AUTH0_DOMAIN
ENV VITE_AUTH0_CLIENT_ID=$AUTH0_CLIENT_ID
ENV VITE_AUTH0_AUDIENCE=$AUTH0_AUDIENCE

RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 4: Build Landing Page
# =============================================================================
FROM node:20-slim AS landing-page-builder

WORKDIR /build
COPY apps/landing-page/package*.json ./
RUN npm ci --production=false

COPY apps/landing-page ./

# Set Auth0 environment variables for the build
ARG AUTH0_DOMAIN
ARG AUTH0_CLIENT_ID
ARG AUTH0_AUDIENCE
ARG VITE_API_URL
ENV VITE_AUTH0_DOMAIN=$AUTH0_DOMAIN
ENV VITE_AUTH0_CLIENT_ID=$AUTH0_CLIENT_ID
ENV VITE_AUTH0_AUDIENCE=$AUTH0_AUDIENCE
ENV VITE_API_URL=$VITE_API_URL

RUN NODE_ENV=production npm run build

# =============================================================================
# Stage 5: Build Tenant Creation
# =============================================================================
FROM node:20-slim AS tenant-creation-builder

WORKDIR /build
COPY apps/tenant-creation/package*.json ./
RUN npm ci --production=false

COPY apps/tenant-creation ./

# Set Auth0 environment variables for the build
ARG AUTH0_DOMAIN
ARG AUTH0_CLIENT_ID
ARG AUTH0_AUDIENCE
ENV VITE_AUTH0_DOMAIN=$AUTH0_DOMAIN
ENV VITE_AUTH0_CLIENT_ID=$AUTH0_CLIENT_ID
ENV VITE_AUTH0_AUDIENCE=$AUTH0_AUDIENCE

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

# Precompile bootsnap for faster boot times
RUN bundle exec bootsnap precompile --gemfile app/ lib/

# Expose port
EXPOSE 3000

# Start the server
CMD ["./start.sh"]
