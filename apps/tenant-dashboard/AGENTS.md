# Tenant Dashboard - Agent Context Guide

## Overview

The Tenant Dashboard is a Vue.js-based interface designed for tenant users to manage their knowledge base, configure their chat widget, and monitor their AI-powered customer support system. It provides a focused, tenant-specific view of the NotSoFAQs platform.

## Architecture

### Core Components

```
src/
├── lib/                # Core utilities
│   ├── api.ts          # API client configuration
│   └── auth.ts         # Authentication utilities
├── stores/             # Pinia state management
│   ├── auth.ts         # Authentication state
│   ├── dashboard.ts    # Dashboard data state
│   ├── kbSources.ts    # Knowledge base state
│   └── widgetConfig.ts # Widget configuration state
├── types/              # TypeScript type definitions
│   └── index.ts        # Shared type definitions
├── views/              # Page components
│   ├── AuthCallbackView.vue    # Auth0 callback handler
│   ├── DashboardLayout.vue     # Main layout component
│   ├── DashboardView.vue       # Dashboard overview
│   ├── LoginView.vue           # Login page
│   ├── OnboardingView.vue      # User onboarding
│   ├── KBSourcesView.vue       # Knowledge base management
│   ├── AddKBSourceView.vue     # Add knowledge source
│   └── WidgetConfigView.vue    # Widget configuration
└── router/             # Vue Router configuration
    └── index.ts        # Route definitions
```

## Key Features

### Tenant-Specific Dashboard
- **Usage Statistics**: Tenant-specific metrics and analytics
- **Recent Activity**: Latest conversations and interactions
- **Quick Actions**: Common tenant operations
- **System Status**: Tenant-specific system health

### Knowledge Base Management
- **Source Management**: Add, edit, and remove knowledge sources
- **Ingestion Monitoring**: Track document processing status
- **Content Validation**: Validate and test knowledge sources
- **Bulk Operations**: Manage multiple sources efficiently

### Widget Configuration
- **Theme Customization**: Customize widget appearance
- **Branding Options**: Logo and color customization
- **Message Configuration**: Customize welcome messages and placeholders
- **Installation Guide**: Widget integration instructions

### User Management
- **Profile Management**: User profile and settings
- **Tenant Information**: View tenant details and status
- **Access Control**: Manage user permissions within tenant

## State Management

### Auth Store (`stores/auth.ts`)
Manages authentication state and user information:

```typescript
interface AuthState {
  user: User | null
  tenant: Tenant | null
  isAuthenticated: boolean
  loading: boolean
  error: string | null
}

interface User {
  id: string
  email: string
  first_name: string
  last_name: string
  role: 'tenant_user'
  tenant_id: string
  auth0_id: string
  auth0_picture?: string
  active: boolean
}

interface Tenant {
  id: string
  name: string
  slug: string
  status: 'active' | 'inactive' | 'suspended'
  created_at: string
  updated_at: string
}
```

#### Key Actions
- `login()`: Initiate Auth0 login flow
- `logout()`: Logout and clear session
- `checkAuth()`: Verify authentication status
- `getUserInfo()`: Fetch current user and tenant information

### Dashboard Store (`stores/dashboard.ts`)
Manages dashboard data and statistics:

```typescript
interface DashboardState {
  stats: DashboardStats | null
  recentConversations: Conversation[]
  widgetConfig: WidgetConfig | null
  tenant: Tenant | null
  loading: boolean
  error: string | null
}

interface DashboardStats {
  kb_sources_count: number
  conversations_count: number
  messages_count: number
  active_api_keys_count: number
}
```

#### Key Actions
- `loadDashboard()`: Load dashboard data and statistics
- `refreshStats()`: Refresh dashboard statistics
- `getRecentActivity()`: Fetch recent tenant activity

### KBSources Store (`stores/kbSources.ts`)
Manages knowledge base sources:

```typescript
interface KBSourcesState {
  sources: KBSource[]
  loading: boolean
  error: string | null
  pagination: PaginationMeta
}

interface KBSource {
  id: string
  name: string
  url: string
  type: 'url' | 'pdf' | 'markdown'
  status: 'pending' | 'processing' | 'completed' | 'failed'
  created_at: string
  updated_at: string
}
```

#### Key Actions
- `fetchSources()`: Load knowledge base sources
- `createSource()`: Add new knowledge source
- `updateSource()`: Update existing source
- `deleteSource()`: Remove knowledge source
- `ingestSource()`: Trigger document ingestion

### WidgetConfig Store (`stores/widgetConfig.ts`)
Manages widget configuration:

```typescript
interface WidgetConfigState {
  config: WidgetConfig | null
  loading: boolean
  error: string | null
}

interface WidgetConfig {
  primary_color: string
  secondary_color: string
  logo_url: string
  welcome_message: string
  placeholder_text: string
  show_sources: boolean
  show_typing_indicator: boolean
}
```

#### Key Actions
- `loadConfig()`: Load widget configuration
- `updateConfig()`: Update widget settings
- `resetConfig()`: Reset to default configuration
- `previewConfig()`: Preview configuration changes

## API Integration

### API Client (`lib/api.ts`)
Centralized API client with authentication and error handling:

```typescript
class ApiClient {
  private baseURL: string
  private authToken: string | null

  // Authentication
  async login(): Promise<void>
  async logout(): Promise<void>
  async me(): Promise<{ user: User; tenant: Tenant }>

  // Dashboard
  async getDashboard(): Promise<DashboardData>

  // Knowledge Base
  async getKBSources(): Promise<KBSource[]>
  async createKBSource(data: CreateKBSourceData): Promise<KBSource>
  async deleteKBSource(id: string): Promise<void>
  async ingestKBSource(id: string): Promise<void>

  // Widget Configuration
  async getWidgetConfig(): Promise<WidgetConfig>
  async updateWidgetConfig(config: WidgetConfig): Promise<WidgetConfig>
  async getInstallationGuide(): Promise<InstallationGuide>
}
```

### API Endpoints
The tenant dashboard interacts with the Rails API:

#### Authentication
```
POST /api/v1/auth/login
GET  /api/v1/auth/callback
POST /api/v1/auth/logout
GET  /api/v1/auth/me
```

#### Dashboard
```
GET /api/v1/tenant_dashboard/dashboard
```

#### Knowledge Base
```
GET    /api/v1/tenant_dashboard/kb_sources
POST   /api/v1/tenant_dashboard/kb_sources
DELETE /api/v1/tenant_dashboard/kb_sources/:id
POST   /api/v1/tenant_dashboard/kb_sources/:id/ingest
```

#### Widget Configuration
```
GET /api/v1/tenant_dashboard/widget_config
PUT /api/v1/tenant_dashboard/widget_config
GET /api/v1/tenant_dashboard/widget_config/installation
```

## User Interface

### Dashboard Layout
The `DashboardLayout.vue` provides the main application structure:

- **Navigation Bar**: Main navigation with tenant branding
- **Content Area**: Dynamic content based on route
- **Responsive Design**: Mobile-friendly layout
- **Tenant Branding**: Tenant-specific styling

### Key Views

#### DashboardView.vue
Main dashboard with tenant overview:
- **Statistics Cards**: Key tenant metrics
- **Recent Conversations**: Latest chat activity
- **Quick Actions**: Common tenant operations
- **Widget Preview**: Live widget preview
- **Hosted Chat Link**: Direct link to hosted chat

#### KBSourcesView.vue
Knowledge base management interface:
- **Source List**: Paginated knowledge source listing
- **Add Source**: Form to add new knowledge sources
- **Source Status**: Processing status indicators
- **Bulk Actions**: Multi-source operations

#### WidgetConfigView.vue
Widget configuration interface:
- **Theme Customization**: Color and branding options
- **Message Configuration**: Welcome messages and placeholders
- **Preview Panel**: Live widget preview
- **Installation Guide**: Integration instructions

### UI Components
- **Responsive Cards**: Statistics and information cards
- **Form Components**: Input forms with validation
- **Status Indicators**: Processing and status indicators
- **Action Buttons**: Primary and secondary actions

## Authentication Flow

### Auth0 Integration
1. **Login Initiation**: User clicks login button
2. **Auth0 Redirect**: Redirected to Auth0 login page
3. **Authentication**: User authenticates with Auth0
4. **Callback Handling**: Auth0 redirects back with code
5. **Token Exchange**: Code exchanged for JWT tokens
6. **User Creation**: User created/updated in database
7. **Tenant Association**: User linked to tenant
8. **Session Establishment**: JWT stored for subsequent requests

### Role-Based Access
- **Tenant User Verification**: Only tenant users can access
- **Tenant Scoping**: Access limited to user's tenant
- **Route Protection**: Protected routes require authentication
- **Permission Checks**: Tenant-scoped feature access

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
VITE_APP_NAME=Tenant Dashboard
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
docker-compose up tenant-dashboard

# Access application
http://localhost:5175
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

## Knowledge Base Management

### Source Types
- **URL Sources**: Web pages and documentation
- **PDF Sources**: PDF documents and manuals
- **Markdown Sources**: Markdown text content

### Ingestion Process
1. **Source Creation**: User adds knowledge source
2. **Validation**: Source URL and format validation
3. **Processing**: AI API processes document
4. **Chunking**: Text split into optimal chunks
5. **Embedding**: Chunks converted to vectors
6. **Storage**: Vectors stored in Qdrant
7. **Status Update**: Processing status updated

### Source Management
- **Add Sources**: Multiple source types supported
- **Edit Sources**: Update source information
- **Delete Sources**: Remove sources and associated data
- **Bulk Operations**: Manage multiple sources
- **Status Monitoring**: Track processing status

## Widget Configuration

### Customization Options
- **Primary Color**: Main widget color scheme
- **Secondary Color**: Accent color for highlights
- **Logo**: Custom logo upload and display
- **Welcome Message**: Custom greeting message
- **Placeholder Text**: Input field placeholder
- **Source Display**: Show/hide source citations
- **Typing Indicator**: Show typing animation

### Installation Options
- **Hosted Chat**: Full-page chat interface
- **Embedded Widget**: Iframe embeddable widget
- **JavaScript SDK**: Programmatic integration
- **API Integration**: Direct API integration

### Preview System
- **Live Preview**: Real-time configuration preview
- **Responsive Preview**: Mobile and desktop previews
- **Theme Testing**: Test different color schemes
- **Message Testing**: Test custom messages

## Analytics & Monitoring

### Tenant Analytics
- **Usage Statistics**: Conversation and message counts
- **Knowledge Base Metrics**: Source effectiveness
- **User Engagement**: User interaction patterns
- **Performance Metrics**: Response times and accuracy

### Dashboard Metrics
- **Knowledge Base Sources**: Number of active sources
- **Total Conversations**: Conversation count
- **Total Messages**: Message count
- **Active API Keys**: API key usage

### Performance Monitoring
- **Response Times**: API response monitoring
- **Error Rates**: System error tracking
- **User Experience**: Frontend performance metrics
- **System Health**: Service status monitoring

## Security Considerations

### Authentication Security
- **JWT Validation**: Secure token validation
- **Auth0 Integration**: OAuth2/OIDC security
- **Session Management**: Secure session handling
- **Tenant Verification**: Tenant-scoped access control

### Data Protection
- **Input Validation**: Client-side validation
- **XSS Prevention**: Cross-site scripting protection
- **CSRF Protection**: Cross-site request forgery prevention
- **Secure Communication**: HTTPS enforcement

### Access Control
- **Tenant Isolation**: Tenant-scoped data access
- **Role Verification**: Tenant user role enforcement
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
- **Debounced Input**: Input debouncing for API calls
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
EXPOSE 5175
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
3. **Tenant Access**: Check user tenant association
4. **Source Processing**: Verify knowledge source processing
5. **Widget Configuration**: Check widget configuration API

### Debug Commands
```bash
# Check API connectivity
curl -H "Authorization: Bearer <token>" http://localhost:3000/api/v1/tenant_dashboard/dashboard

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
- **Advanced Analytics**: More detailed tenant analytics
- **Bulk Source Management**: Enhanced bulk operations
- **Custom Themes**: More widget customization options
- **Integration Tools**: Additional integration options
- **Multi-Language**: Internationalization support

### Technical Improvements
- **Real-Time Updates**: WebSocket integration
- **Advanced Caching**: Redis integration
- **Performance**: Further optimization
- **Testing**: Comprehensive test coverage
- **Monitoring**: Application monitoring and alerting

---

*This document provides comprehensive context for AI agents working on the tenant dashboard. For project-wide context, refer to the root AGENTS.md file.*
