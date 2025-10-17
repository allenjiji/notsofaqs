# Local Development Guide - Single Service Architecture

This guide explains how to set up and run your NotSoFAQs application locally with the new single-service architecture.

## 🏗️ **Local Architecture**

**Single Service Setup:**
```
Local Development:
├── Docker Services:
│   ├── PostgreSQL (port 5432)
│   ├── Qdrant (port 6333)
│   ├── AI API (port 8000)
│   └── Rails API (port 3000) - serves all frontends
└── Frontend Applications:
    ├── Admin Dashboard (served from Rails)
    ├── Hosted Chat (served from Rails)
    └── Tenant Dashboard (served from Rails)
```

## 🚀 **Quick Start**

### 1. **Setup Environment**
```bash
# Copy environment template
cp env.local.example .env

# Edit .env with your actual values
# - OpenAI API key
# - Auth0 configuration
# - Generate secure keys
```

### 2. **Start Development Environment**
```bash
# Start everything
./scripts/dev-start.sh
```

### 3. **Access Applications**
- **Admin Dashboard:** http://admin.localhost.localdomain:3000
- **Hosted Chat:** http://demo.localhost.localdomain:3000/ask
- **Tenant Dashboard:** http://demo.localhost.localdomain:3000/ask/manage
- **API Health:** http://localhost:3000/api/v1/health

## 📋 **Detailed Setup**

### Step 1: Environment Configuration

1. **Copy environment template:**
   ```bash
   cp env.local.example .env
   ```

2. **Update .env with your values:**
   ```bash
   # Required: OpenAI API Key
   OPENAI_API_KEY=sk-your-actual-openai-key

   # Required: Auth0 Configuration
   AUTH0_DOMAIN=your-domain.auth0.com
   AUTH0_CLIENT_ID=your-client-id
   AUTH0_CLIENT_SECRET=your-client-secret
   AUTH0_AUDIENCE=https://your-domain.auth0.com/api/v2/

   # Generate secure keys
   SECRET_KEY_BASE=$(rails secret)
   JWT_SECRET_KEY=$(rails secret)
   QDRANT_API_KEY=your-secure-qdrant-key
   ADMIN_API_KEY=your-secure-admin-key
   ```

### Step 2: Install Dependencies

```bash
# Install frontend dependencies
cd apps/admin-dashboard && npm install
cd ../tenant-dashboard && npm install
cd ../hosted-chat && npm install
cd ../..
```

### Step 3: Start Development Environment

```bash
# Option 1: Use the startup script (recommended)
./scripts/dev-start.sh

# Option 2: Manual startup
docker-compose up -d
./scripts/dev-build-frontend.sh
```

## 🔧 **Development Workflow**

### Frontend Development

1. **Make changes to frontend code**
2. **Rebuild frontends:**
   ```bash
   ./scripts/dev-build-frontend.sh
   ```
3. **Refresh browser** to see changes

### Backend Development

1. **Make changes to Rails code**
2. **Rails auto-reloads** (no restart needed)
3. **Check logs:**
   ```bash
   docker-compose logs -f rails
   ```

### Database Changes

1. **Create migration:**
   ```bash
   docker-compose exec rails bin/rails generate migration YourMigration
   ```

2. **Run migration:**
   ```bash
   docker-compose exec rails bin/rails db:migrate
   ```

## 📁 **Local URLs and Routing**

### Subdomain Routing
The local setup uses `localhost.localdomain` subdomains:

- **`admin.localhost.localdomain:3000`** → Admin Dashboard
- **`demo.localhost.localdomain:3000/ask`** → Hosted Chat
- **`demo.localhost.localdomain:3000/ask/manage`** → Tenant Dashboard
- **`localhost:3000`** → Main domain (landing page)

### API Endpoints
- **`localhost:3000/api/v1/health`** → Health check
- **`localhost:3000/api/v1/tenants/demo`** → Tenant info
- **`localhost:3000/api/v1/chat/query`** → Chat API

## 🛠️ **Useful Commands**

### Docker Commands
```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f rails
docker-compose logs -f ai
docker-compose logs -f db
```

### Rails Commands
```bash
# Rails console
docker-compose exec rails bin/rails console

# Run migrations
docker-compose exec rails bin/rails db:migrate

# Seed database
docker-compose exec rails bin/rails db:seed

# Generate secret
docker-compose exec rails bin/rails secret
```

### Frontend Commands
```bash
# Build all frontends
./scripts/dev-build-frontend.sh

# Build specific frontend
cd apps/admin-dashboard && npm run build
cd apps/tenant-dashboard && npm run build
cd apps/hosted-chat && npm run build
```

## 🔍 **Troubleshooting**

### Common Issues

#### 1. **Frontend Not Loading**
- **Symptom:** "Frontend is being built" message
- **Solution:** Run `./scripts/dev-build-frontend.sh`

#### 2. **Subdomain Not Working**
- **Symptom:** Wrong frontend served
- **Solution:** Check `/etc/hosts` file:
  ```bash
  # Add to /etc/hosts
  127.0.0.1 admin.localhost.localdomain
  127.0.0.1 demo.localhost.localdomain
  ```

#### 3. **Database Connection Issues**
- **Symptom:** Database connection errors
- **Solution:** Check if PostgreSQL is running:
  ```bash
  docker-compose ps
  docker-compose logs db
  ```

#### 4. **Port Conflicts**
- **Symptom:** Port already in use
- **Solution:** Stop conflicting services or change ports in docker-compose.yml

### Debug Commands

```bash
# Check service status
docker-compose ps

# Check service health
curl http://localhost:3000/api/v1/health
curl http://localhost:8000/health
curl http://localhost:6333/healthz

# Check Rails logs
docker-compose logs rails

# Check database
docker-compose exec db psql -U postgres -d notsofaqs_development
```

## 📊 **Service Ports**

| Service | Port | URL |
|---------|------|-----|
| Rails API | 3000 | http://localhost:3000 |
| AI API | 8000 | http://localhost:8000 |
| PostgreSQL | 5432 | localhost:5432 |
| Qdrant | 6333 | http://localhost:6333 |

## 🎯 **Development Tips**

1. **Use the startup script** for consistent environment setup
2. **Check logs regularly** to catch issues early
3. **Test subdomain routing** with different tenant names
4. **Use Rails console** for database debugging
5. **Monitor Qdrant UI** at http://localhost:6333/dashboard

## 🔄 **Hot Reloading**

- **Rails:** Auto-reloads on code changes
- **Frontend:** Requires rebuild with `./scripts/dev-build-frontend.sh`
- **Database:** Requires migration restart
- **Docker:** Requires container restart for config changes

## 📝 **Next Steps**

1. **Set up your .env file** with actual API keys
2. **Start the development environment**
3. **Test all frontend applications**
4. **Verify API endpoints**
5. **Set up your Auth0 configuration**

---

**🎉 Happy coding!** Your local development environment is now ready with the new single-service architecture.
