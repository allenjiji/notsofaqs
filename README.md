# AskAway

A comprehensive RAG (Retrieval-Augmented Generation) platform that provides intelligent FAQ responses for multi-tenant organizations. Built with FastAPI, Rails, Vue.js, Qdrant vector database, and OpenAI.

## 🚀 Quick Start

### Monorepo Development

This is a monorepo containing multiple applications and packages:

- **apps/ai-api/**: FastAPI backend service for RAG processing
- **apps/web-rails/**: Rails API gateway with authentication and tenant management
- **apps/hosted-chat/**: Vue.js full-page chat application
- **apps/admin-dashboard/**: Vue.js admin interface for platform management
- **apps/tenant-dashboard/**: Vue.js interface for tenant users
- **apps/widget-embed/**: Vue.js embeddable chat widget
- **packages/**: Shared libraries and components

### Prerequisites

- **Docker & Docker Compose** - For containerized deployment
- **OpenAI API Key** - Required for AI responses
- **Python 3.10+** (optional, for local development)

### Environment Setup

1. **Create environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Add your OpenAI API key to `.env`:**
   ```bash
   OPENAI_API_KEY=your_openai_api_key_here
   ```

### 🐳 Docker Setup (Recommended)

**Start all services:**
```bash
docker-compose up -d
```

**Check service status:**
```bash
docker-compose ps
```

**View logs:**
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f ai
docker-compose logs -f qdrant
docker-compose logs -f frontend
```

**Stop services:**
```bash
docker-compose down
```

### 🐍 Local Development Setup

**Install Poetry (if not installed):**
```bash
curl -sSL https://install.python-poetry.org | python3 -
```

**Install dependencies:**
```bash
cd apps/ai-api
poetry install
```

**Start Qdrant locally:**
```bash
docker run -p 6333:6333 qdrant/qdrant:latest
```

**Run the API server:**
```bash
cd apps/ai-api
poetry run uvicorn src.main:app --reload --host 0.0.0.0 --port 8000
```

**Run the frontend:**
```bash
cd frontend
python -m http.server 8000
```

## 📡 API Endpoints

### Health Check
```bash
curl http://localhost:8000/health
```

### Query FAQ
```bash
curl -X POST http://localhost:8000/query \
  -H "Content-Type: application/json" \
  -d '{
    "tenant_id": "demo",
    "question": "How do I reset my password?"
  }'
```

### Ingest Documents
```bash
curl -X POST http://localhost:8000/ingest \
  -H "Content-Type: application/json" \
  -d '{
    "tenant_id": "demo",
    "url": "https://example.com/faq"
  }'
```

## 🌐 Access Points

- **Frontend**: http://localhost:3000
- **API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **Qdrant Dashboard**: http://localhost:6333/dashboard

## 🏗️ Monorepo Structure

```
askaway/
├── apps/
│   ├── ai-api/                  # FastAPI Backend API
│   │   ├── src/
│   │   │   ├── api/             # FastAPI routers
│   │   │   │   └── routers/
│   │   │   │       ├── ingest.py    # Document ingestion
│   │   │   │       └── query.py     # FAQ querying
│   │   │   ├── core/            # Core configuration
│   │   │   ├── ingest/          # Document processing
│   │   │   ├── rag/             # RAG pipeline
│   │   │   │   ├── chunking.py      # Text chunking
│   │   │   │   ├── embeddings.py    # Vector embeddings
│   │   │   │   ├── generate.py      # Response generation
│   │   │   │   ├── pipeline.py      # RAG pipeline
│   │   │   │   └── retriever.py     # Document retrieval
│   │   │   ├── store/           # Vector database
│   │   │   └── utils/           # Utilities
│   │   ├── Dockerfile
│   │   ├── pyproject.toml
│   │   └── poetry.lock
│   ├── web-rails/               # Rails API gateway
│   ├── hosted-chat/             # Vue.js full-page chat
│   ├── admin-dashboard/         # Vue.js admin interface
│   ├── tenant-dashboard/        # Vue.js tenant interface
│   └── widget-embed/            # Vue.js embeddable widget
├── packages/
│   ├── widget-loader/           # Plain JS loader
│   ├── ui/                      # Shared UI components
│   ├── ts-types/                # Shared TS types
│   └── js-sdk/                  # Optional SDK
├── scripts/                     # Development and build scripts
├── docker-compose.yml
├── package.json                 # JS workspaces root
├── .gitignore
└── README.md
```

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `OPENAI_API_KEY` | OpenAI API key for AI responses | Required |
| `QDRANT_URL` | Qdrant vector database URL | `http://qdrant:6333` |
| `COLLECTION_PREFIX` | Prefix for Qdrant collections | `tenant_` |

### Docker Services

- **qdrant**: Vector database (port 6333)
- **ai**: FastAPI backend (port 8000)
- **frontend**: Static HTML frontend (port 3000)

## 🛠️ Development Commands

### Docker Commands
```bash
# Build and start
docker-compose up --build

# Start in background
docker-compose up -d

# Stop services
docker-compose down

# Rebuild specific service
docker-compose build ai

# Execute commands in running container
docker-compose exec ai bash
```

### Python Commands
```bash
# Install dependencies
poetry install

# Add new dependency
poetry add package-name

# Run tests (when available)
poetry run pytest

# Format code
poetry run black src/
poetry run isort src/

# Type checking
poetry run mypy src/
```

## 🐛 Troubleshooting

### Common Issues

**1. OpenAI API Key Error**
```bash
# Check if API key is set
echo $OPENAI_API_KEY

# Verify in .env file
cat .env
```

**2. Qdrant Connection Issues**
```bash
# Check Qdrant is running
curl http://localhost:6333/healthz

# Check Docker logs
docker-compose logs qdrant
```

**3. Port Conflicts**
```bash
# Check what's using ports
lsof -i :8000
lsof -i :6333
lsof -i :3000

# Kill processes if needed
kill -9 <PID>
```

**4. Docker Build Issues**
```bash
# Clean Docker cache
docker system prune -a

# Rebuild without cache
docker-compose build --no-cache
```

### Reset Everything
```bash
# Stop and remove all containers, networks, volumes
docker-compose down -v

# Remove all Docker images
docker system prune -a

# Start fresh
docker-compose up --build
```

## 📝 Notes

- The application uses Poetry for Python dependency management
- Qdrant vector database persists data in Docker volumes
- Frontend is a simple HTML file with Tailwind CSS
- API includes CORS middleware for cross-origin requests
- Health check endpoint monitors Qdrant connectivity

## 🔄 Quick Reference

**Start everything:**
```bash
docker-compose up -d
```

**Check status:**
```bash
docker-compose ps
```

**View logs:**
```bash
docker-compose logs -f
```

**Stop everything:**
```bash
docker-compose down
```

**Access frontend:**
http://localhost:3000

**Access API docs:**
http://localhost:8000/docs# Railway deployment trigger Thu Oct 23 23:40:00 IST 2025
