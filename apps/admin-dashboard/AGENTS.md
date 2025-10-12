# Admin Dashboard - Agent Context Guide

## Overview

The Admin Dashboard is a Vue.js-based administrative interface for NotSoFAQs platform management. It provides comprehensive tenant management, analytics, user administration, and system monitoring capabilities for platform administrators.

## Architecture

### Core Components

```
src/
├── components/          # Vue components
│   └── ui/             # Reusable UI components
│       ├── Button.vue  # Button component
│       ├── Card.vue    # Card component
│       ├── Input.vue   # Input component
│       └── Modal.vue   # Modal component
├── lib/                # Core utilities
│   ├── api.ts          # API client configuration
│   ├── auth0.ts        # Auth0 integration
│   └── utils.ts        # Utility functions
├── stores/             # Pinia state management
│   ├── auth.ts         # Authentication state
│   └── tenants.ts      # Tenant management state
├── types/              # TypeScript type definitions
│   └── index.ts        # Shared type definitions
├── views/              # Page components
│   ├── AuthCallbackView.vue    # Auth0 callback handler
│   ├── DashboardLayout.vue     # Main layout component
│   ├── DashboardView.vue       # Dashboard overview
│   ├── LoginView.vue           # Login page
│   ├── OnboardingView.vue      # User onboarding
│   ├── TenantsView.vue         # Tenant list
│   ├── TenantDetailView.vue    # Tenant details
│   └── tenant/                 # Tenant-specific views
│       ├── AnalyticsView.vue   # Tenant analytics
│       ├── ConversationsView.vue # Conversation management
│       ├── KBSourcesView.vue   # Knowledge base management
│       ├── SettingsView.vue    # Tenant settings
│       └── UsersView.vue       # User management
└── router/             # Vue Router configuration
    └── index.ts        # Route definitions
```

## Key Features

### Authentication & Authorization
- **Auth0 Integration**: OAuth2/OIDC authentication
- **Admin Role Verification**: Admin-only access control
- **JWT Token Management**: Secure token handling
- **Session Management**: Persistent user sessions

### Tenant Management
- **Tenant Overview**: Comprehensive tenant dashboard
- **Tenant Creation**: Create new tenants with validation
- **Tenant Settings**: Configure tenant-specific settings
- **Tenant Analytics**: Usage statistics and metrics
- **Tenant Status Management**: Activate/deactivate tenants

### User Administration
- **User Management**: View and manage platform users
- **Role Assignment**: Assign admin and tenant_user roles
- **User Analytics**: User activity and engagement metrics
- **Access Control**: Manage user permissions

### Analytics & Monitoring
- **Platform Analytics**: Overall platform statistics
- **Tenant Analytics**: Per-tenant usage metrics
- **Conversation Analytics**: Chat conversation statistics
- **Performance Monitoring**: System performance metrics

### Knowledge Base Management
- **KB Source Management**: Manage knowledge base sources
- **Ingestion Monitoring**: Document processing status
- **Content Analytics**: Knowledge base effectiveness
- **Source Validation**: Validate and test sources

## State Management

### Auth Store (`stores/auth.ts`)
Manages authentication state and user information:

```typescript
interface AuthState {
  user: User | null
  isAuthenticated: boolean
  loading: boolean
  error: string | null
}

interface User {
  id: string
  email: string
  first_name: string
  last_name: string
  role: 'admin' | 'tenant_user'
  tenant_id?: string
  auth0_id: string
  auth0_picture?: string
  active: boolean
}
```

#### Key Actions
- `login()`: Initiate Auth0 login flow
- `logout()`: Logout and clear session
- `checkAuth()`: Verify authentication status
- `getUserInfo()`: Fetch current user information

### Tenants Store (`stores/tenants.ts`)
Manages tenant data and operations:

```typescript
interface TenantsState {
  tenants: Tenant[]
  currentTenant: Tenant | null
  loading: boolean
  error: string | null
  pagination: PaginationMeta
}

interface Tenant {
  id: string
  name: string
  slug: string
  status: 'active' | 'inactive' | 'suspended'
  created_at: string
  updated_at: string
  conversations_count: number
  kb_sources_count: number
  api_keys_count: number
  users_count: number
}
```

#### Key Actions
- `fetchTenants()`: Load tenant list with pagination
- `createTenant()`: Create new tenant
- `updateTenant()`: Update tenant information
- `deleteTenant()`: Delete tenant
- `getTenantDetails()`: Fetch detailed tenant information

## API Integration

### API Client (`lib/api.ts`)
Centralized API client with authentication and error handling:

```typescript
class ApiClient {
  private baseURL: string
  private authToken: string | null

  async get<T>(endpoint: string): Promise<T>
  async post<T>(endpoint: string, data: any): Promise<T>
  async put<T>(endpoint: string, data: any): Promise<T>
  async delete<T>(endpoint: string): Promise<T>
}
```

### API Endpoints
The admin dashboard interacts with the Rails API:

#### Authentication
```
POST /api/v1/auth/login
GET  /api/v1/auth/callback
POST /api/v1/auth/logout
GET  /api/v1/auth/me
```

#### Tenant Management
```
GET    /api/v1/admin/tenants
POST   /api/v1/admin/tenants
GET    /api/v1/admin/tenants/:id
PUT    /api/v1/admin/tenants/:id
DELETE /api/v1/admin/tenants/:id
GET    /api/v1/admin/tenants/:id/validate_slug
```

#### Analytics
```
GET /api/v1/admin/tenants/:id/analytics/dashboard
GET /api/v1/admin/tenants/:id/analytics/conversations
GET /api/v1/admin/tenants/:id/analytics/messages
```

## User Interface

### Dashboard Layout
The `DashboardLayout.vue` provides the main application structure:

- **Sidebar Navigation**: Main navigation menu
- **Top Bar**: User information and controls
- **Content Area**: Dynamic content based on route
- **Responsive Design**: Mobile-friendly layout

### Key Views

#### DashboardView.vue
Main dashboard with platform overview:
- **Statistics Cards**: Key platform metrics
- **Recent Tenants**: Latest tenant activity
- **Quick Actions**: Common administrative tasks
- **System Status**: Platform health indicators

#### TenantsView.vue
Tenant management interface:
- **Tenant List**: Paginated tenant listing
- **Search & Filter**: Tenant search functionality
- **Bulk Actions**: Multi-tenant operations
- **Status Management**: Tenant status controls

#### TenantDetailView.vue
Detailed tenant management:
- **Tenant Overview**: Comprehensive tenant information
- **Analytics Dashboard**: Usage statistics and metrics
- **Settings Management**: Tenant configuration
- **User Management**: Tenant user administration

### UI Components

#### Reusable Components
- **Button.vue**: Consistent button styling
- **Card.vue**: Content card layout
- **Input.vue**: Form input components
- **Modal.vue**: Modal dialog components

## Authentication Flow

### Auth0 Integration
1. **Login Initiation**: User clicks login button
2. **Auth0 Redirect**: Redirected to Auth0 login page
3. **Authentication**: User authenticates with Auth0
4. **Callback Handling**: Auth0 redirects back with code
5. **Token Exchange**: Code exchanged for JWT tokens
6. **User Creation**: User created/updated in database
7. **Session Establishment**: JWT stored for subsequent requests

### Role-Based Access
- **Admin Verification**: Only admin users can access dashboard
- **Route Protection**: Protected routes require authentication
- **Permission Checks**: Role-based feature access
- **Session Validation**: Continuous authentication verification

## Configuration

### Environment Variables
```bash
# Auth0 Configuration
VITE_AUTH0_DOMAIN=dev-xxx.auth0.com
VITE_AUTH0_CLIENT_ID=xxx
VITE_AUTH0_AUDIENCE=https://dev-xxx.auth0.com/api/v2/

# API Configuration
VITE_API_BASE_URL=http://localhost:3000/api/v1

# Application Configuration
VITE_APP_NAME=NotSoFAQs Admin
VITE_APP_VERSION=1.0.0
```

### Build Configuration
- **Vite**: Modern build tool for fast development
- **TypeScript**: Type-safe development
- **Tailwind CSS**: Utility-first CSS framework
- **Vue 3**: Composition API and modern Vue features

## Development

### Local Development
```bash
# Install dependencies
npm install

# Start development server
npm run dev

# Build for production
npm run build

# Preview production build
npm run preview
```

### Docker Development
```bash
# Start with Docker Compose
docker-compose up admin-dashboard

# Access application
http://localhost:5174
```

### Testing
```bash
# Run tests (when available)
npm run test

# Run linting
npm run lint

# Type checking
npm run type-check
```

## Analytics & Monitoring

### Platform Analytics
- **Total Tenants**: Number of active tenants
- **Total Conversations**: Platform-wide conversation count
- **Total Users**: Registered user count
- **System Health**: Service status monitoring

### Tenant Analytics
- **Usage Statistics**: Tenant-specific metrics
- **Conversation Analytics**: Chat volume and patterns
- **Knowledge Base Analytics**: KB source effectiveness
- **User Engagement**: User activity metrics

### Performance Monitoring
- **Response Times**: API response monitoring
- **Error Rates**: System error tracking
- **Resource Usage**: System resource monitoring
- **User Experience**: Frontend performance metrics

## Security Considerations

### Authentication Security
- **JWT Validation**: Secure token validation
- **Auth0 Integration**: OAuth2/OIDC security
- **Session Management**: Secure session handling
- **Role Verification**: Admin role enforcement

### Data Protection
- **Input Validation**: Client-side validation
- **XSS Prevention**: Cross-site scripting protection
- **CSRF Protection**: Cross-site request forgery prevention
- **Secure Communication**: HTTPS enforcement

### Access Control
- **Admin-Only Access**: Restricted to admin users
- **Route Protection**: Protected route access
- **API Security**: Secure API communication
- **Audit Logging**: User action logging

## Error Handling

### Error States
- **Authentication Errors**: Login and session errors
- **API Errors**: Backend service errors
- **Network Errors**: Connectivity issues
- **Validation Errors**: Input validation errors

### Error Recovery
- **Retry Mechanisms**: Automatic retry for failed requests
- **Fallback States**: Graceful error handling
- **User Feedback**: Clear error messages
- **Debug Information**: Development error details

## Performance Optimization

### Loading Optimization
- **Lazy Loading**: Route-based code splitting
- **Component Lazy Loading**: Dynamic component loading
- **Asset Optimization**: Optimized images and assets
- **Caching**: API response caching

### Runtime Performance
- **Virtual Scrolling**: Large list optimization
- **Debounced Search**: Search input optimization
- **Memory Management**: Proper cleanup and disposal
- **Bundle Optimization**: Minimized bundle size

## Deployment

### Production Build
```bash
# Build for production
npm run build

# Output in dist/ directory
```

### Docker Deployment
```dockerfile
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build
EXPOSE 5174
CMD ["npm", "run", "preview"]
```

### Environment Configuration
- **Production API**: Configure production API endpoints
- **Auth0 Production**: Production Auth0 configuration
- **CDN Integration**: Static asset CDN configuration
- **SSL Configuration**: HTTPS enforcement

## Troubleshooting

### Common Issues
1. **Authentication Failures**: Check Auth0 configuration
2. **API Connection**: Verify API endpoint configuration
3. **Permission Errors**: Check user role and permissions
4. **Tenant Loading**: Verify tenant data and API responses
5. **Build Errors**: Check dependencies and configuration

### Debug Commands
```bash
# Check API connectivity
curl -H "Authorization: Bearer <token>" http://localhost:3000/api/v1/admin/tenants

# Check Auth0 configuration
# Verify Auth0 domain and client ID

# Check console logs
# Open browser dev tools and check console
```

### Development Tools
- **Vue DevTools**: Vue.js debugging extension
- **Network Tab**: API request monitoring
- **Console Logs**: Application logging
- **Local Storage**: Session data inspection

## Future Enhancements

### Planned Features
- **Advanced Analytics**: More detailed analytics and reporting
- **Bulk Operations**: Bulk tenant and user management
- **System Monitoring**: Real-time system monitoring
- **Audit Logs**: Comprehensive audit trail
- **Multi-Language**: Internationalization support

### Technical Improvements
- **Real-Time Updates**: WebSocket integration
- **Advanced Caching**: Redis integration
- **Performance**: Further optimization
- **Testing**: Comprehensive test coverage
- **Monitoring**: Application monitoring and alerting

---

*This document provides comprehensive context for AI agents working on the admin dashboard. For project-wide context, refer to the root AGENTS.md file.*
