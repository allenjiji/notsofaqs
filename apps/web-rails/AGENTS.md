# Web Rails Gateway - Agent Context Guide

## Overview

The Web Rails application serves as the main API gateway for NotSoFAQs, providing authentication, tenant management, and orchestration between frontend applications and the AI API service. Built with Rails 8, it handles user management, tenant isolation, and API routing.

## Architecture

### Core Components

```
app/
├── controllers/
│   ├── api/v1/           # API controllers
│   │   ├── admin/        # Admin-only endpoints
│   │   ├── tenant_dashboard/ # Tenant user endpoints
│   │   ├── auth/         # Authentication endpoints
│   │   ├── chat_controller.rb
│   │   ├── health_controller.rb
│   │   ├── kb_sources_controller.rb
│   │   ├── tenants_controller.rb
│   │   ├── webhooks_controller.rb
│   │   └── widget_config_controller.rb
│   └── application_controller.rb
├── models/               # ActiveRecord models
│   ├── user.rb          # User model with Auth0 integration
│   ├── tenant.rb        # Tenant model
│   ├── kb_source.rb     # Knowledge base sources
│   ├── conversation.rb  # Chat conversations
│   ├── message.rb       # Chat messages
│   ├── api_key.rb       # API keys for tenants
│   └── widget_config.rb # Widget configurations
├── services/            # Business logic services
│   └── neeto_form_webhook_service.rb
├── middleware/          # Custom middleware
│   └── tenant_resolver.rb
└── jobs/               # Background jobs
```

## Key Features

### Authentication & Authorization
- **Auth0 Integration**: OAuth2/OIDC authentication
- **JWT Token Management**: Secure token handling
- **Role-Based Access**: Admin and tenant_user roles
- **Tenant Association**: Users linked to specific tenants

### Multi-Tenant Architecture
- **Tenant Resolution**: Subdomain and path-based tenant detection
- **Data Isolation**: Complete tenant data segregation
- **API Key Management**: Tenant-specific API keys
- **Widget Configuration**: Per-tenant widget settings

### API Gateway
- **Request Routing**: Routes to appropriate services
- **AI API Integration**: Proxies requests to AI service
- **Response Formatting**: Consistent API responses
- **Error Handling**: Centralized error management

### Webhook Processing
- **NeetoForm Integration**: Form submission processing
- **Automatic KB Creation**: Webhook-triggered knowledge base updates
- **Tenant Resolution**: Email-based tenant identification

## API Endpoints

### Authentication
```
POST /api/v1/auth/login      # Auth0 login
GET  /api/v1/auth/callback   # Auth0 callback
POST /api/v1/auth/register   # User registration
POST /api/v1/auth/refresh    # Token refresh
POST /api/v1/auth/logout     # User logout
GET  /api/v1/auth/me         # Current user info
```

### Public Endpoints (No Auth Required)
```
GET  /api/v1/health                    # Health check
POST /api/v1/chat/query               # Chat query
GET  /api/v1/chat/conversation/:id    # Get conversation
GET  /api/v1/tenants/:slug            # Get tenant info
GET  /api/v1/tenants/:slug/validate   # Validate tenant + API key
GET  /api/v1/widget_config            # Get widget config
POST /api/v1/kb_sources               # Create KB source
POST /api/v1/kb_sources/:id/ingest    # Ingest KB source
```

### Admin Endpoints (Admin Auth Required)
```
GET    /api/v1/admin/tenants                    # List all tenants
POST   /api/v1/admin/tenants                    # Create tenant
GET    /api/v1/admin/tenants/:id                # Get tenant details
PUT    /api/v1/admin/tenants/:id                # Update tenant
DELETE /api/v1/admin/tenants/:id                # Delete tenant
GET    /api/v1/admin/tenants/:id/validate_slug  # Validate tenant slug
GET    /api/v1/admin/tenants/:id/analytics/dashboard    # Analytics
GET    /api/v1/admin/tenants/:id/analytics/conversations # Conversation analytics
GET    /api/v1/admin/tenants/:id/analytics/messages     # Message analytics
```

### Tenant Dashboard Endpoints (Tenant User Auth Required)
```
GET  /api/v1/tenant_dashboard/dashboard         # Dashboard data
GET  /api/v1/tenant_dashboard/kb_sources        # List KB sources
POST /api/v1/tenant_dashboard/kb_sources        # Create KB source
POST /api/v1/tenant_dashboard/kb_sources/:id/ingest # Ingest KB source
GET  /api/v1/tenant_dashboard/widget_config     # Get widget config
PUT  /api/v1/tenant_dashboard/widget_config     # Update widget config
GET  /api/v1/tenant_dashboard/widget_config/installation # Installation guide
```

### Webhook Endpoints
```
POST /api/v1/webhooks/neetoform  # NeetoForm webhook processing
```

## Database Schema

### Core Models

#### User Model
```ruby
# Attributes
- id: primary key
- email: unique email address
- first_name: user's first name
- last_name: user's last name
- role: 'admin' or 'tenant_user'
- tenant_id: foreign key to tenant
- auth0_id: Auth0 user identifier
- auth0_picture: profile picture URL
- active: boolean status
```

#### Tenant Model
```ruby
# Attributes
- id: primary key
- name: tenant display name
- slug: unique URL slug
- status: 'active', 'inactive', 'suspended'
- created_at, updated_at: timestamps
```

#### KBSource Model
```ruby
# Attributes
- id: primary key
- tenant_id: foreign key to tenant
- name: source display name
- url: source URL
- type: 'url', 'pdf', 'markdown'
- status: 'pending', 'processing', 'completed', 'failed'
- created_at, updated_at: timestamps
```

#### Conversation Model
```ruby
# Attributes
- id: primary key
- tenant_id: foreign key to tenant
- session_id: unique session identifier
- created_at, updated_at: timestamps
```

#### Message Model
```ruby
# Attributes
- id: primary key
- conversation_id: foreign key to conversation
- role: 'user' or 'assistant'
- content: message content
- created_at: timestamps
```

## Authentication Flow

### Auth0 Integration
1. **Login**: User redirected to Auth0 login page
2. **Callback**: Auth0 redirects with authorization code
3. **Token Exchange**: Code exchanged for JWT tokens
4. **User Creation**: User created/updated in database
5. **Session**: JWT stored and used for subsequent requests

### JWT Token Structure
```json
{
  "sub": "auth0|user_id",
  "email": "user@example.com",
  "given_name": "John",
  "family_name": "Doe",
  "picture": "https://...",
  "iat": 1234567890,
  "exp": 1234567890
}
```

### Role-Based Access Control
- **Admin Users**: Full access to all tenants and system functions
- **Tenant Users**: Access limited to their associated tenant
- **Public Access**: Limited endpoints for widget functionality

## Tenant Resolution

### Middleware: TenantResolver
The `TenantResolver` middleware extracts tenant context from requests:

#### Subdomain Resolution
```
demo.notsofaq.com     -> tenant: "demo"
acme.notsofaq.com     -> tenant: "acme"
www.notsofaq.com      -> tenant: nil (main site)
```

#### Path Resolution
```
notsofaq.com/c/demo   -> tenant: "demo"
notsofaq.com/c/acme   -> tenant: "acme"
```

#### Query Parameter Resolution
```
notsofaq.com/chat?tenant=demo -> tenant: "demo"
```

### Tenant Context Usage
- **Request Scoping**: All database queries scoped to tenant
- **API Key Validation**: Tenant-specific API key validation
- **Widget Configuration**: Tenant-specific widget settings
- **Data Isolation**: Complete tenant data separation

## AI API Integration

### Request Proxying
The Rails API acts as a proxy to the AI API service:

```ruby
# Chat query proxying
def query
  response = ai_api_client.post('/query', {
    tenant_id: current_tenant.slug,
    question: params[:question]
  })
  render json: response.body
end
```

### Error Handling
- **Service Unavailable**: Graceful handling of AI API downtime
- **Timeout Handling**: Request timeout management
- **Error Propagation**: Consistent error responses

## Webhook Processing

### NeetoForm Integration
The `NeetoFormWebhookService` processes form submissions:

1. **Webhook Reception**: Receives form submission data
2. **Tenant Resolution**: Identifies tenant from user email
3. **KB Source Creation**: Creates knowledge base sources
4. **Document Ingestion**: Triggers AI API document processing

### Webhook Security
- **Signature Verification**: Webhook signature validation (TODO)
- **Rate Limiting**: Request rate limiting
- **Error Handling**: Comprehensive error logging

## Configuration

### Environment Variables
```bash
# Database
DATABASE_URL=postgres://user:pass@host:port/db

# AI API Integration
AI_BASE_URL=http://ai:8000

# Auth0 Configuration
AUTH0_DOMAIN=dev-xxx.auth0.com
AUTH0_CLIENT_ID=xxx
AUTH0_CLIENT_SECRET=xxx
AUTH0_AUDIENCE=https://dev-xxx.auth0.com/api/v2/
JWT_SECRET_KEY=xxx

# Frontend URLs
FRONTEND_URL=http://localhost:3000
```

### Rails Configuration
- **API Only**: Rails configured for API-only mode
- **CORS**: Cross-origin resource sharing enabled
- **Solid Queue**: Background job processing
- **Solid Cache**: Caching layer
- **Solid Cable**: WebSocket support

## Development

### Local Development
```bash
# Install dependencies
bundle install

# Setup database
bin/rails db:create db:migrate db:seed

# Start server
bin/rails server
```

### Docker Development
```bash
# Start with Docker Compose
docker-compose up rails

# Access Rails console
docker-compose exec rails bin/rails console

# Run migrations
docker-compose exec rails bin/rails db:migrate
```

### Testing
```bash
# Run tests
bin/rails test

# Run specific test
bin/rails test test/controllers/api/v1/chat_controller_test.rb
```

## Security Considerations

### Authentication Security
- **JWT Validation**: Secure JWT token validation
- **Auth0 Integration**: OAuth2/OIDC security best practices
- **Session Management**: Secure session handling
- **CSRF Protection**: Cross-site request forgery protection

### API Security
- **Input Validation**: Request parameter validation
- **SQL Injection Prevention**: ActiveRecord protection
- **Rate Limiting**: API rate limiting (via Rack::Attack)
- **CORS Configuration**: Proper CORS setup

### Data Protection
- **Tenant Isolation**: Complete data segregation
- **API Key Security**: Secure API key management
- **Audit Logging**: Request and response logging
- **Error Handling**: Secure error responses

## Performance Optimization

### Database Optimization
- **Query Optimization**: Efficient ActiveRecord queries
- **Indexing**: Proper database indexes
- **Connection Pooling**: Database connection management
- **Caching**: Application-level caching

### API Performance
- **Response Caching**: Cached responses where appropriate
- **Background Jobs**: Async processing for heavy operations
- **Request Optimization**: Efficient request handling
- **Monitoring**: Performance monitoring and alerting

## Monitoring & Logging

### Application Logs
- **Request Logging**: All API requests logged
- **Error Tracking**: Comprehensive error logging
- **Performance Metrics**: Response time tracking
- **Audit Trails**: User action logging

### Health Monitoring
- **Health Checks**: Service health endpoints
- **Database Monitoring**: Database connectivity checks
- **External Service Monitoring**: AI API health checks
- **Alerting**: Error and performance alerting

## Troubleshooting

### Common Issues
1. **Database Connection**: Check PostgreSQL connectivity
2. **Auth0 Integration**: Verify Auth0 configuration
3. **AI API Integration**: Check AI service connectivity
4. **Tenant Resolution**: Verify subdomain configuration
5. **JWT Validation**: Check JWT secret and configuration

### Debug Commands
```bash
# Check Rails logs
tail -f log/development.log

# Rails console
bin/rails console

# Check database
bin/rails db:version

# Test AI API connection
curl http://localhost:8000/health
```

### Error Analysis
- **Log Analysis**: Review application logs
- **Database Queries**: Check slow query logs
- **API Responses**: Monitor API response times
- **Authentication Issues**: Check Auth0 logs

## Future Enhancements

### Planned Features
- **Advanced Analytics**: Detailed usage analytics
- **Multi-Language Support**: Internationalization
- **Advanced Webhooks**: More webhook integrations
- **API Versioning**: API version management

### Technical Improvements
- **Microservices**: Service decomposition
- **Event-Driven Architecture**: Async communication
- **Advanced Caching**: Redis integration
- **Performance Optimization**: Further performance improvements

---

*This document provides comprehensive context for AI agents working on the Rails web gateway. For project-wide context, refer to the root AGENTS.md file.*
