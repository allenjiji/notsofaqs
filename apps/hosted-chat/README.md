# Hosted Chat Application

A Vue.js-based hosted chat application that connects to the NotSoFAQs API for AI-powered customer support.

## Features

- **Real-time Chat Interface**: Clean, responsive chat UI with loading states and error handling
- **Tenant Management**: Multi-tenant support with automatic tenant detection from URLs
- **API Integration**: Organized API service layer with proper authentication
- **Widget Configuration**: Dynamic theming and configuration per tenant
- **Responsive Design**: Mobile-first design that works on all screen sizes
- **Docker Support**: Containerized deployment with Docker Compose

## Architecture

### Frontend Structure

```
src/
├── components/          # Vue components
├── lib/                # Core utilities and configuration
├── services/           # API service layer
├── stores/             # Pinia stores for state management
└── views/              # Page components
```

### API Services

- **ChatApiService**: Handles chat queries and responses
- **WidgetConfigApiService**: Manages widget configuration
- **TenantApiService**: Handles tenant validation and information

### State Management

- **ChatStore**: Manages chat state, questions, and responses
- **WidgetStore**: Handles widget configuration and theming
- **TenantStore**: Manages tenant information and validation

## Configuration

### Environment Variables

- `VITE_API_BASE`: API base URL (default: `http://localhost:3000/api/v1`)

### URL Patterns for Tenant Detection

The application automatically detects tenants from URLs using these patterns:

1. **Subdomain**: `tenant.morethanfaqs.com`
2. **Path**: `morethanfaqs.com/c/tenant`
3. **Query Parameter**: `morethanfaqs.com/chat?tenant=tenant`

### Development Parameters

- `?tenant=demo`: Override tenant
- `?pubkey=pub_demo`: Override API key
- `?mock=1`: Enable mock mode
- `?dev=1`: Enable development mode
- `?devTheme=1`: Show theme toggle
- `?q=question`: Pre-fill question

## Development

### Prerequisites

- Node.js 20+
- Docker and Docker Compose (for containerized development)

### Local Development

1. Install dependencies:
   ```bash
   npm install
   ```

2. Start development server:
   ```bash
   npm run dev
   ```

3. Access the application:
   - Default: `http://localhost:5173`
   - With tenant: `http://localhost:5173?tenant=demo&pubkey=pub_demo`

### Docker Development

1. Start all services:
   ```bash
   docker-compose up
   ```

2. Access the hosted chat:
   - `http://localhost:5173`

3. Access the Rails API:
   - `http://localhost:3000`

## API Endpoints

### Chat
- `POST /api/v1/chat/query` - Send chat query

### Widget Configuration
- `GET /api/v1/widget_config?tenant_id={tenant}` - Get widget config
- `PUT /api/v1/widget_config?tenant_id={tenant}` - Update widget config

### Tenant Management
- `GET /api/v1/tenants/{tenant}` - Get tenant information
- `GET /api/v1/tenants/{tenant}/validate?pubkey={key}` - Validate tenant and API key

## Authentication

The application uses API keys for authentication:

- **Header**: `X-NONFAQS-PUBKEY: {public_key}`
- **Query Parameter**: `?pubkey={public_key}`

## Testing

### Sample Tenants

The application includes sample data for testing:

- **Demo Tenant**: `tenant=demo`, `pubkey=pub_demo`
- **Sample Tenant**: `tenant=sample`, `pubkey=pub_sample`

### Mock Mode

Enable mock mode for testing without API calls:
```
http://localhost:5173?mock=1
```

## Production Deployment

### Environment Configuration

1. Set production API base URL:
   ```bash
   export VITE_API_BASE=https://api.morethanfaqs.com/api/v1
   ```

2. Build for production:
   ```bash
   npm run build
   ```

### Docker Production

1. Update `docker-compose.yml` with production environment variables
2. Deploy with Docker Compose:
   ```bash
   docker-compose -f docker-compose.prod.yml up -d
   ```

## Troubleshooting

### Common Issues

1. **Tenant not found**: Check tenant slug and API key combination
2. **CORS errors**: Ensure API allows requests from your domain
3. **Configuration errors**: Verify environment variables and API endpoints

### Debug Mode

Enable debug mode to see detailed error information:
```
http://localhost:5173?dev=1
```

## Contributing

1. Follow the existing code structure and patterns
2. Add proper TypeScript types for new features
3. Update tests for new functionality
4. Ensure responsive design for all UI changes
5. Update documentation for API changes