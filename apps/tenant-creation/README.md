# Tenant Creation App

This Vue.js application handles the tenant creation flow for new users. It provides a clean interface for users to create their organization after signing in.

## Features

- **Authentication Flow**: Integrates with Auth0 for user authentication
- **Tenant Creation**: Allows users to create their organization with custom slug
- **Slug Validation**: Real-time validation of organization slugs
- **Responsive Design**: Mobile-first responsive interface
- **Error Handling**: Comprehensive error handling and user feedback

## Flow

1. User visits `/create-app`
2. If not authenticated, they're prompted to sign in
3. After authentication, they can create their organization
4. Upon successful creation, they're redirected to their tenant dashboard

## Development

```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build
```

## Environment Variables

- `VITE_API_BASE`: API base URL (default: http://localhost:3000/api/v1)
- `VITE_AUTH0_DOMAIN`: Auth0 domain
- `VITE_AUTH0_CLIENT_ID`: Auth0 client ID

## API Endpoints

- `POST /api/v1/tenants/create`: Create a new tenant
- `GET /api/v1/tenants/validate_slug`: Validate tenant slug availability
- `GET /api/v1/auth/me`: Get current user information

