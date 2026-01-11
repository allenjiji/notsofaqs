# Local Development Guide (No Docker)

This guide explains how to set up and run the "AskAway" AskAway project locally without using Docker. This "Bare Metal" setup requires installing individual dependencies on your machine.

## 1. System Requirements

Ensure you have the following installed on your Mac:
- **Ruby**: v3.2.0+ (Check with `ruby -v`)
- **Python**: v3.10+ (Check with `python3 --version`)
- **Node.js**: v18+ (Check with `node -v`)
- **PostgreSQL**: (Install via `brew install postgresql`)
- **Redis**: (Install via `brew install redis`)
- **Qdrant**: (Install via `brew install qdrant`)

## 2. Initial Setup

### A. Configure Hosts File
Run the provided helper script to set up subdomains (admin, demo, etc.) in your `/etc/hosts` file:
```bash
sudo ./scripts/setup-hosts.sh
```

### B. Install Dependencies

#### 1. Frontends
Build all frontend applications and copy them to the Rails public directory so they can be served.
```bash
./scripts/dev-build-frontend.sh
```

#### 2. AI API (Python/FastAPI)
```bash
cd apps/ai-api
pip3 install poetry
poetry install
cd ../..
```

#### 3. Web API (Rails)
```bash
cd apps/web-rails
bundle install
# Create database and run migrations
bin/rails db:create db:migrate
cd ../..
```

## 3. Running the Application

You will need to run multiple terminal tabs to keep all services active.

### Tab 1: Infrastructure Services
Ensure your background services are running. If you installed via Homebrew, you can start them as services:
```bash
brew services start postgresql
brew services start redis
brew services start qdrant
```
*Alternatively, run `postgres`, `redis-server`, and `qdrant` in separate tabs.*

### Tab 2: AI API
Start the Python RAG service.
```bash
cd apps/ai-api
poetry run uvicorn src.main:app --port 8000 --reload
```

### Tab 3: Rails API & Web Server
Start the main application server.
```bash
cd apps/web-rails
bin/rails server -p 3000
```

## 4. Accessing the App

Once everything is running, access the apps at the following URLs:

- **Landing Page**: [http://localhost:3000](http://localhost:3000)
- **Hosted Chat (Demo)**: [http://demo.localhost.localdomain:3000/ask](http://demo.localhost.localdomain:3000/ask)
- **Tenant Dashboard**: [http://demo.localhost.localdomain:3000/manage](http://demo.localhost.localdomain:3000/manage)
- **Admin Dashboard**: [http://admin.localhost.localdomain:3000](http://admin.localhost.localdomain:3000)

## Troubleshooting
- **Missing Environment Variables**: Make sure you have a `.env` file in `apps/web-rails` and `apps/ai-api` (or a root `.env` linked correctly). Use `.env.example` as a template.
- **Qdrant Connection**: Ensure Qdrant is running on port 6333 (`curl http://localhost:6333/healthz`).
