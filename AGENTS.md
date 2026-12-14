# NotSoFAQs - AI Agent Context Guide

## Project Overview

NotSoFAQs is a multi-tenant retrieval-augmented question answering platform. Tenants supply documents; visitors ask questions and get answers built only from those documents, with the passages used shown alongside.

The project was called AskAway earlier in its life, and that name still appears in infrastructure: container names, the getaskaway.com domain in route constraints, and the askaway_* database identifiers.

## Architecture Overview

### Core Components

1. **AI API Service** (`apps/ai-api/`) - FastAPI backend providing RAG capabilities
2. **Web Rails Gateway** (`apps/web-rails/`) - Rails API gateway with authentication and tenant management
3. **Hosted Chat** (`apps/hosted-chat/`) - Vue.js full-page chat application
4. **Admin Dashboard** (`apps/admin-dashboard/`) - Vue.js admin interface for platform management
5. **Tenant Dashboard** (`apps/tenant-dashboard/`) - Vue.js interface for tenant users
6. **Widget Embed** - Embeddable chat widget (not yet implemented)
7. **Shared Packages** (`packages/`) - Shared libraries and components

### Technology Stack

- **Backend**: FastAPI (Python), Rails 8 (Ruby)
- **Frontend**: Vue.js 3, TypeScript, Tailwind CSS
- **Database**: PostgreSQL, Qdrant (vector database)
- **Authentication**: Auth0, JWT
- **Deployment**: Docker, Railway
- **AI/ML**: OpenAI GPT-4, LangChain, Vector embeddings

## Key Features

### Multi-Tenant Architecture
- Tenant isolation with separate knowledge bases
- Subdomain-based routing (`tenant.getaskaway.com`)
- API key-based authentication per tenant
- Tenant-specific widget configurations

### RAG Pipeline
- Document ingestion (URLs, PDFs, Markdown)
- Text chunking and vector embeddings
- Semantic search with Qdrant
- AI-powered response generation with citations

### User Management
- Auth0 integration for authentication
- Role-based access (admin, tenant_user)
- Tenant association and permissions

### Widget System
- Configurable chat widgets
- Dynamic theming per tenant
- Embeddable iframe components
- Real-time chat interface

## Development Environment

### Prerequisites
- Docker & Docker Compose
- Node.js 20+
- Python 3.10+ (for local development)
- OpenAI API Key

### Quick Start
```bash
# Start all services
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f
```

### Service Ports
- **Rails API**: http://localhost:3000
- **AI API**: http://localhost:8000
- **Hosted Chat**: http://localhost:5173
- **Admin Dashboard**: http://localhost:5174
- **Tenant Dashboard**: http://localhost:5175
- **Qdrant**: http://localhost:6333
- **PostgreSQL**: localhost:5432

## Data Flow

### Chat Query Flow
1. User submits question via hosted chat or widget
2. Request goes to Rails API with tenant context
3. Rails API forwards to AI API with tenant_id
4. AI API retrieves relevant documents from Qdrant
5. AI generates response with citations
6. Response returned through Rails API to frontend

### Document Ingestion Flow
1. Admin/tenant user adds knowledge source
2. Rails API validates and stores metadata
3. AI API processes document (URL/PDF/Markdown)
4. Text is chunked and embedded
5. Vectors stored in Qdrant with tenant isolation

## Authentication & Authorization

### Auth0 Integration
- OAuth2/OIDC authentication
- JWT token management
- User profile synchronization
- Role-based access control

### API Authentication
- Public API keys for widget access
- JWT tokens for authenticated users
- Tenant-scoped permissions

## Database Schema

### Core Models
- **Users**: Auth0 integration, roles, tenant association
- **Tenants**: Multi-tenant isolation, settings, API keys
- **KBSources**: Knowledge base sources, ingestion status
- **Conversations**: Chat sessions, message history
- **Messages**: Individual chat messages with metadata
- **WidgetConfigs**: Tenant-specific widget settings

## Deployment

### Railway Configuration
- Multi-service deployment
- Custom domain setup
- Wildcard subdomain support
- Environment variable management

### Docker Services
- PostgreSQL database
- Qdrant vector database
- Rails API gateway
- AI API service
- Frontend applications

## Development Guidelines

### Code Organization
- Monorepo structure with clear separation
- Shared packages for common functionality
- Consistent API patterns across services
- TypeScript for frontend applications

### API Design
- RESTful endpoints with consistent naming
- JSON responses with proper error handling
- Tenant context in all requests
- Comprehensive API documentation

### Frontend Architecture
- Vue.js 3 with Composition API
- Pinia for state management
- Tailwind CSS for styling
- TypeScript for type safety

## Common Tasks

### Adding New Features
1. Identify which service(s) need changes
2. Update API endpoints if needed
3. Modify frontend components
4. Update database schema if required
5. Test across all affected services

### Debugging Issues
1. Check service logs: `docker-compose logs [service]`
2. Verify database connectivity
3. Check API endpoint responses
4. Validate tenant context and permissions
5. Test with different tenant configurations

### Performance Optimization
1. Monitor Qdrant query performance
2. Optimize vector search parameters
3. Cache frequently accessed data
4. Implement proper pagination
5. Monitor OpenAI API usage

## Security Considerations

### Data Protection
- Tenant data isolation
- API key management
- Input validation and sanitization
- CORS configuration
- Rate limiting

### Authentication Security
- JWT token validation
- Auth0 integration security
- Session management
- Role-based access enforcement

## Monitoring & Analytics

### Key Metrics
- Tenant usage statistics
- Conversation volumes
- API response times
- Knowledge base effectiveness
- User engagement metrics

### Logging
- Structured logging across services
- Error tracking and alerting
- Performance monitoring
- Audit trails for admin actions

## Future Enhancements

### Planned Features
- Advanced analytics dashboard
- Multi-language support
- Custom AI model training
- Advanced widget customization
- Integration with external systems

### Technical Improvements
- Microservices architecture
- Event-driven communication
- Advanced caching strategies
- Performance optimization
- Scalability improvements

## Troubleshooting

### Common Issues
1. **Service startup failures**: Check Docker logs and environment variables
2. **Database connection issues**: Verify PostgreSQL and Qdrant connectivity
3. **Authentication problems**: Check Auth0 configuration and JWT tokens
4. **Tenant resolution issues**: Verify subdomain configuration and middleware
5. **API key validation**: Check tenant API key configuration

### Debug Commands
```bash
# Check service health
curl http://localhost:3000/api/v1/health
curl http://localhost:8000/health

# Test tenant resolution
curl -H "Host: demo.localhost:3000" http://localhost:3000/api/v1/tenants/demo

# Check Qdrant status
curl http://localhost:6333/healthz
```

## Contact & Support

For development questions or issues:
- Check service-specific AGENTS.md files
- Review API documentation
- Check Docker logs for errors
- Verify environment configuration

---

*This document provides comprehensive context for AI agents working on the NotSoFAQs project. For specific application details, refer to the individual AGENTS.md files in each app directory.*
