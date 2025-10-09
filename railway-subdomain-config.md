# Railway Subdomain Configuration for NotSoFAQs

## Overview
This document explains how to configure subdomain-based tenant routing for NotSoFAQs on Railway.

## Architecture
- **Main Domain**: `notsofaq.com` (Railway app)
- **Tenant Subdomains**: `{tenant}.notsofaq.com` (Wildcard DNS)
- **API**: `api.notsofaq.com` (Railway app)

## DNS Configuration

### 1. Main Domain Setup
```
notsofaq.com          A    [Railway IP]
www.notsofaq.com      A    [Railway IP]
```

### 2. Wildcard Subdomain Setup
```
*.notsofaq.com        CNAME   notsofaq.com
```

### 3. API Subdomain (Optional)
```
api.notsofaq.com      CNAME   notsofaq.com
```

## Railway Configuration

### 1. Custom Domain Setup
1. Go to Railway Dashboard
2. Select your project
3. Go to Settings > Domains
4. Add custom domain: `notsofaq.com`
5. Add wildcard domain: `*.notsofaq.com`

### 2. Environment Variables
```bash
# Main domain
FRONTEND_URL=https://notsofaq.com

# Allowed origins for CORS
ALLOWED_ORIGINS=https://notsofaq.com,https://*.notsofaq.com

# API base URL for hosted chat
VITE_API_BASE=https://api.notsofaq.com/api/v1
```

## Subdomain Routing Logic

### 1. Tenant Resolution
The `TenantResolver` middleware extracts tenant slugs from subdomains:

```ruby
# Examples:
# demo.notsofaq.com     -> tenant: "demo"
# acme.notsofaq.com     -> tenant: "acme"
# www.notsofaq.com      -> tenant: nil (main site)
```

### 2. Hosted Chat Routing
- **Main Site**: `notsofaq.com` (landing page)
- **Tenant Chat**: `{tenant}.notsofaq.com` (hosted chat)
- **Admin Dashboard**: `admin.notsofaq.com` (admin interface)

## SSL Certificate
Railway automatically provides SSL certificates for:
- `notsofaq.com`
- `*.notsofaq.com` (wildcard)

## Testing Subdomains Locally
Add to `/etc/hosts`:
```
127.0.0.1 demo.notsofaq.com
127.0.0.1 acme.notsofaq.com
127.0.0.1 admin.notsofaq.com
```

## Production Deployment Checklist
- [ ] DNS records configured
- [ ] Railway custom domains added
- [ ] SSL certificates active
- [ ] Environment variables set
- [ ] Auth0 callback URLs updated
- [ ] CORS origins configured
- [ ] Health checks passing
