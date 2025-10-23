# Production Deployment Checklist for getaskaway.com

## 🚀 Pre-Deployment Configuration

### 1. **DNS Configuration**
```bash
# Main domain
getaskaway.com          A    [Railway IP]

# Wildcard subdomain for tenants
*.getaskaway.com        CNAME   getaskaway.com

# Admin subdomain
admin.getaskaway.com    CNAME   getaskaway.com
```

### 2. **Railway Configuration**
- [ ] Add custom domain: `getaskaway.com`
- [ ] Add wildcard domain: `*.getaskaway.com`
- [ ] Add admin domain: `admin.getaskaway.com`
- [ ] Verify SSL certificates are active

### 3. **Environment Variables**
Set these in Railway dashboard:

```bash
# Main domain configuration
FRONTEND_URL=https://getaskaway.com
ALLOWED_ORIGINS=https://getaskaway.com,https://*.getaskaway.com,https://admin.getaskaway.com

# API base URLs
VITE_API_BASE_URL=https://getaskaway.com/api/v1
VITE_API_BASE=https://getaskaway.com/api/v1

# Auth0 Configuration
AUTH0_DOMAIN=dev-k5zxibxw1zo6iimq.us.auth0.com
AUTH0_CLIENT_ID=OQJ90E2ZyWurJS7QEvEtJmG5xF2v3w73
AUTH0_CLIENT_SECRET=<REDACTED_AUTH0_CLIENT_SECRET>
AUTH0_AUDIENCE=https://dev-k5zxibxw1zo6iimq.us.auth0.com/api/v2/
JWT_SECRET_KEY=<REDACTED_JWT_SECRET_KEY>

# Auth0 Callback URLs
AUTH0_CALLBACK_URL=https://admin.getaskaway.com/callback
AUTH0_LOGOUT_URL=https://admin.getaskaway.com

# AI API Integration
AI_BASE_URL=https://ai-api.railway.internal

# OpenAI Configuration
OPENAI_API_KEY=<REDACTED_OPENAI_API_KEY>

# Rails Configuration
RAILS_ENV=production
SECRET_KEY_BASE=<REDACTED_SECRET_KEY_BASE>

# Qdrant Configuration
QDRANT_URL=https://qdrant.railway.internal

# Frontend Application Environment Variables
VITE_AUTH0_DOMAIN=dev-k5zxibxw1zo6iimq.us.auth0.com
VITE_AUTH0_CLIENT_ID=OQJ90E2ZyWurJS7QEvEtJmG5xF2v3w73
VITE_AUTH0_AUDIENCE=https://dev-k5zxibxw1zo6iimq.us.auth0.com/api/v2/
VITE_DEFAULT_TENANT=demo
VITE_DEFAULT_PUBKEY=pub_demo
```

### 4. **Auth0 Dashboard Updates**
- [ ] **Allowed Callback URLs**: `https://admin.getaskaway.com/callback`
- [ ] **Allowed Logout URLs**: `https://admin.getaskaway.com`
- [ ] **Allowed Web Origins**:
  - `https://admin.getaskaway.com`
  - `https://getaskaway.com`
  - `https://*.getaskaway.com`

## 🔧 Code Changes Made

### 1. **Rails Routes Updated**
- ✅ Added production subdomain constraints for `getaskaway.com`
- ✅ Admin dashboard: `admin.getaskaway.com`
- ✅ Tenant subdomains: `{tenant}.getaskaway.com`
- ✅ Main domain: `getaskaway.com`

### 2. **Frontend API Configuration Updated**
- ✅ Tenant Dashboard API client supports `getaskaway.com`
- ✅ Admin Dashboard API client supports `getaskaway.com`
- ✅ Hosted Chat API client supports `getaskaway.com`

### 3. **Environment Configuration Updated**
- ✅ Auth0 callback URLs corrected
- ✅ Production domain references updated

## 🧪 Testing Checklist

### 1. **Main Domain**
- [ ] `https://getaskaway.com` → Landing page
- [ ] `https://www.getaskaway.com` → Landing page

### 2. **Admin Dashboard**
- [ ] `https://admin.getaskaway.com` → Admin dashboard
- [ ] `https://admin.getaskaway.com/callback` → Auth0 callback
- [ ] Login/logout functionality works

### 3. **Tenant Subdomains**
- [ ] `https://demo.getaskaway.com` → Hosted chat
- [ ] `https://demo.getaskaway.com/ask` → Hosted chat
- [ ] `https://demo.getaskaway.com/manage` → Tenant dashboard
- [ ] `https://demo.getaskaway.com/callback` → Auth0 callback

### 4. **API Endpoints**
- [ ] `https://getaskaway.com/api/v1/health` → Health check
- [ ] `https://demo.getaskaway.com/api/v1/tenants/demo` → Tenant info
- [ ] `https://demo.getaskaway.com/api/v1/chat/query` → Chat API
- [ ] `https://demo.getaskaway.com/api/v1/widget_config` → Widget config

### 5. **Authentication**
- [ ] Admin login via Auth0
- [ ] Tenant dashboard login via Auth0
- [ ] API key authentication for hosted chat

## 🚨 Common Issues & Solutions

### 1. **CORS Errors**
- **Issue**: Cross-origin requests blocked
- **Solution**: Verify `ALLOWED_ORIGINS` includes all subdomains

### 2. **SSL Certificate Issues**
- **Issue**: Mixed content or SSL errors
- **Solution**: Ensure all URLs use `https://` in production

### 3. **Auth0 Callback Errors**
- **Issue**: 404 on `/callback` route
- **Solution**: Verify Auth0 callback URL matches Rails route

### 4. **Subdomain Not Resolving**
- **Issue**: Tenant subdomain shows main site
- **Solution**: Check DNS wildcard configuration

### 5. **API Key Authentication Fails**
- **Issue**: "Invalid tenant or API key" errors
- **Solution**: Verify API keys exist in database for production

## 📋 Deployment Steps

1. **Build Frontend Applications**
   ```bash
   ./scripts/build-frontend.sh
   ```

2. **Deploy to Railway**
   - Push code to main branch
   - Railway will auto-deploy

3. **Verify Deployment**
   - Check Railway logs for errors
   - Test all endpoints from checklist

4. **Update DNS**
   - Point domains to Railway IP
   - Wait for DNS propagation

5. **Final Testing**
   - Run through complete testing checklist
   - Verify all functionality works

## 🔍 Monitoring

### Health Checks
- [ ] `https://getaskaway.com/up` → Returns 200
- [ ] `https://getaskaway.com/api/v1/health` → Returns 200

### Logs to Monitor
- Rails application logs
- Auth0 authentication logs
- API request logs
- Error logs

## 📞 Support

If issues arise:
1. Check Railway deployment logs
2. Verify environment variables
3. Test DNS resolution
4. Check Auth0 configuration
5. Review browser console for errors
