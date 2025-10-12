# Hosted Chat Application - Agent Context Guide

## Overview

The Hosted Chat application is a Vue.js-based full-page chat interface that provides AI-powered customer support. It automatically detects tenants from URLs and provides a clean, responsive chat experience with real-time messaging, widget configuration, and tenant management.

## Development Principles

### Production-Grade Development
- **No Hacks**: Avoid temporary solutions, hardcoded values, or workarounds unless explicitly requested
- **Security First**: Implement proper authentication, validation, and error handling
- **Clean Architecture**: Use proper patterns, separation of concerns, and maintainable code
- **User Experience**: Prioritize clean URLs, simple interfaces, and intuitive workflows
- **Scalability**: Design for growth and multiple tenants without hardcoded limitations

### Code Quality Standards
- **Type Safety**: Use TypeScript properly with proper interfaces and validation
- **Error Handling**: Implement comprehensive error handling and user feedback
- **Performance**: Optimize for production with proper caching and efficient API calls
- **Testing**: Write testable code with proper separation of concerns
- **Documentation**: Maintain clear, up-to-date documentation

### Anti-Patterns to Avoid
- **Hardcoded Values**: Never hardcode API keys, tenant slugs, or configuration values
- **URL Pollution**: Avoid adding technical parameters (API keys, tokens) to user-facing URLs
- **Temporary Solutions**: Don't implement "quick fixes" that compromise user experience
- **Security Bypasses**: Never skip proper validation or authentication for convenience
- **Hardcoded Tenant Logic**: Avoid tenant-specific code that doesn't scale to new tenants
- **Frontend-Only Solutions**: Don't put business logic in frontend that belongs in backend

## Architecture

### Core Components

```
src/
├── components/          # Vue components
│   ├── AnswerCard.vue   # Chat message display
│   ├── AskBar.vue       # Question input component
│   ├── EmptyState.vue   # Empty chat state
│   ├── HeaderBar.vue    # Application header
│   ├── LoadingSkeleton.vue # Loading states
│   ├── RotatingQuestions.vue # Sample questions
│   └── SourceChip.vue   # Citation display
├── lib/                # Core utilities
│   ├── api.ts          # API configuration
│   ├── config.ts       # Runtime configuration
│   ├── sanitize.ts     # HTML sanitization
│   ├── theme.ts        # Theme management
│   ├── types.ts        # TypeScript types
│   └── util.ts         # Utility functions
├── services/           # API service layer
│   └── api.ts          # API client services
├── stores/             # Pinia state management
│   ├── chat.ts         # Chat state management
│   ├── tenant.ts       # Tenant state management
│   └── widget.ts       # Widget configuration state
├── views/              # Page components
│   └── ChatView.vue    # Main chat interface
└── router/             # Vue Router configuration
    └── index.ts        # Route definitions
```

## Key Features

### Multi-Tenant Support
- **Automatic Tenant Detection**: URL-based tenant resolution
- **Subdomain Support**: `tenant.notsofaq.com` routing
- **Path Support**: `notsofaq.com/c/tenant` routing
- **Query Parameter Support**: `?tenant=slug` parameter
- **Smart API Key Validation**: Backend validates tenant status and API key existence without requiring specific keys in URLs

### Tenant Validation Architecture
The hosted chat uses a **smart validation system** that enables clean URLs:

1. **Clean URLs**: Users can share simple URLs like `/c/tenant` without API keys
2. **Backend Validation**: Rails API validates tenant status and API key existence
3. **Generic API Keys**: Frontend uses `pub_{tenant}` pattern for validation
4. **Security**: Backend ensures tenant is active and has valid API keys
5. **User Experience**: No technical complexity for end users

**Example Flow**:
- User visits: `https://hosted-chat-production.up.railway.app/c/thommysdaily-daily`
- Frontend generates: API key `pub_thommysdaily-daily`
- Backend validates: Tenant exists, is active, and has API keys
- Result: Chat loads successfully with clean URL

### Real-Time Chat Interface
- **Conversation Management**: Session-based conversations
- **Message History**: Persistent conversation history
- **Loading States**: Smooth loading indicators
- **Error Handling**: Graceful error management
- **Citation Support**: Source citations with links

### Widget Configuration
- **Dynamic Theming**: Tenant-specific themes
- **Custom Branding**: Logo and color customization
- **Responsive Design**: Mobile-first responsive layout
- **Accessibility**: WCAG compliance features

### Development Features
- **Mock Mode**: Offline testing capability
- **Dev Theme Toggle**: Theme switching for development
- **URL Pre-filling**: Pre-fill questions via URL parameters
- **Debug Mode**: Development debugging features

## Tenant Detection

### URL Patterns
The application automatically detects tenants using these patterns:

#### Subdomain Detection
```
demo.notsofaq.com     -> tenant: "demo"
acme.notsofaq.com     -> tenant: "acme"
www.notsofaq.com      -> tenant: null (main site)
```

#### Path Detection
```
notsofaq.com/c/demo   -> tenant: "demo"
notsofaq.com/c/acme   -> tenant: "acme"
```

#### Query Parameter Detection
```
notsofaq.com/chat?tenant=demo -> tenant: "demo"
```

### Development Parameters
- `?tenant=demo`: Override tenant detection
- `?pubkey=pub_demo`: Override API key
- `?mock=1`: Enable mock mode for testing
- `?dev=1`: Enable development mode
- `?devTheme=1`: Show theme toggle
- `?q=question`: Pre-fill question

## State Management

### Chat Store (`stores/chat.ts`)
Manages chat-related state and operations:

```typescript
interface ChatState {
  question: string
  messages: Message[]
  conversationId: string | null
  sessionId: string
  loading: boolean
  error: string | null
}

interface Message {
  id: string
  role: 'user' | 'assistant'
  content: string
  created_at: string
  citations?: Citation[]
}
```

#### Key Actions
- `askQuestion()`: Submit question to API
- `loadConversation()`: Load conversation history
- `initializeSession()`: Create new chat session
- `clearMessages()`: Clear chat history

### Tenant Store (`stores/tenant.ts`)
Manages tenant information and validation:

```typescript
interface TenantState {
  tenant: TenantInfo | null
  isValid: boolean
  loading: boolean
  error: string | null
}

interface TenantInfo {
  id: string
  name: string
  slug: string
  status: string
  widget_config: WidgetConfig
}
```

#### Key Actions
- `loadTenant()`: Load tenant information
- `validateTenant()`: Validate tenant and API key
- `clearError()`: Clear validation errors

### Widget Store (`stores/widget.ts`)
Manages widget configuration and theming:

```typescript
interface WidgetState {
  config: WidgetConfig | null
  theme: ThemeConfig
  loading: boolean
  error: string | null
}

interface WidgetConfig {
  primary_color: string
  secondary_color: string
  logo_url: string
  welcome_message: string
  placeholder_text: string
}
```

#### Key Actions
- `loadConfig()`: Load widget configuration
- `applyTheme()`: Apply theme configuration
- `updateConfig()`: Update widget settings

## API Integration

### API Services (`services/api.ts`)
Organized API service layer with proper error handling:

#### ChatApiService
```typescript
class ChatApiService {
  async query(question: string, tenantId: string, sessionId?: string)
  async getConversation(sessionId: string)
  async testConnection(tenantId: string)
}
```

#### WidgetConfigApiService
```typescript
class WidgetConfigApiService {
  async getConfig(tenantId: string)
  async updateConfig(tenantId: string, config: WidgetConfig)
}
```

#### TenantApiService
```typescript
class TenantApiService {
  async getTenant(tenantId: string)
  async validateTenant(tenantId: string, apiKey: string)
}
```

### Authentication
- **API Key Authentication**: `X-NONFAQS-PUBKEY` header
- **Query Parameter**: `?pubkey=key` parameter
- **Automatic Key Detection**: From tenant configuration

## Configuration

### Environment Variables
```bash
# API Configuration
VITE_API_BASE=http://localhost:3000/api/v1

# Development Configuration
VITE_DEV_MODE=true
VITE_MOCK_MODE=false
```

### Runtime Configuration
The application uses a `RuntimeConfig` interface for dynamic configuration:

```typescript
interface RuntimeConfig {
  apiBase: string
  tenant: string
  pubKey: string
  mock: boolean
  dev: boolean
  devTheme: boolean
  initialQuestion?: string
}
```

## User Interface

### Chat Interface
- **Message Display**: Clean message bubbles with citations
- **Input Field**: Auto-resizing text input
- **Send Button**: Submit questions with loading states
- **Sample Questions**: Rotating sample questions
- **Empty State**: Welcome message and guidance

### Responsive Design
- **Mobile-First**: Optimized for mobile devices
- **Tablet Support**: Responsive tablet layout
- **Desktop Enhancement**: Enhanced desktop experience
- **Touch-Friendly**: Touch-optimized interactions

### Accessibility
- **Keyboard Navigation**: Full keyboard support
- **Screen Reader**: ARIA labels and descriptions
- **Color Contrast**: WCAG compliant color schemes
- **Focus Management**: Proper focus handling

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
docker-compose up hosted-chat

# Access application
http://localhost:5173
```

### Testing
```bash
# Run tests (when available)
npm run test

# Test with mock mode
http://localhost:5173?mock=1

# Test with specific tenant
http://localhost:5173?tenant=demo&pubkey=pub_demo
```

## Component Architecture

### ChatView.vue
Main application component that orchestrates all functionality:

```vue
<template>
  <div class="chat-container">
    <HeaderBar />
    <div class="chat-content">
      <EmptyState v-if="!hasMessages" />
      <div v-else class="messages">
        <AnswerCard v-for="message in messages" :key="message.id" :message="message" />
      </div>
    </div>
    <AskBar @ask="handleAsk" />
  </div>
</template>
```

### Key Components

#### AnswerCard.vue
Displays chat messages with citations and formatting.

#### AskBar.vue
Handles question input and submission with validation.

#### HeaderBar.vue
Application header with tenant information and controls.

#### RotatingQuestions.vue
Displays sample questions to help users get started.

## Error Handling

### Error States
- **Network Errors**: API connectivity issues
- **Validation Errors**: Invalid tenant or API key
- **Server Errors**: Backend service errors
- **Timeout Errors**: Request timeout handling

### Error Recovery
- **Retry Mechanisms**: Automatic retry for failed requests
- **Fallback States**: Graceful degradation
- **User Feedback**: Clear error messages
- **Debug Information**: Development error details

## Performance Optimization

### Loading Optimization
- **Lazy Loading**: Component lazy loading
- **Code Splitting**: Route-based code splitting
- **Asset Optimization**: Optimized assets and images
- **Caching**: API response caching

### Runtime Performance
- **Virtual Scrolling**: Large message list optimization
- **Debounced Input**: Input debouncing for API calls
- **Memory Management**: Proper cleanup and disposal
- **Bundle Optimization**: Minimized bundle size

## Security Considerations

### Input Sanitization
- **HTML Sanitization**: Safe HTML rendering
- **XSS Prevention**: Cross-site scripting protection
- **Input Validation**: Client-side validation
- **Content Security**: Secure content handling

### API Security
- **API Key Protection**: Secure API key handling
- **HTTPS Enforcement**: Secure communication
- **CORS Configuration**: Proper CORS setup
- **Request Validation**: Input validation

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
EXPOSE 5173
CMD ["npm", "run", "preview"]
```

### Environment Configuration
- **Production API**: Configure production API endpoints
- **CDN Integration**: Static asset CDN configuration
- **SSL Configuration**: HTTPS enforcement
- **Domain Configuration**: Custom domain setup

## Troubleshooting

### Common Issues
1. **Tenant Not Found**: Check tenant slug and API key
2. **CORS Errors**: Verify API CORS configuration
3. **Authentication Issues**: Check API key validity
4. **Theme Not Loading**: Verify widget configuration
5. **Messages Not Sending**: Check API connectivity

### Debug Commands
```bash
# Check API connectivity
curl -H "X-NONFAQS-PUBKEY: pub_demo" http://localhost:3000/api/v1/tenants/demo/validate

# Test with mock mode
http://localhost:5173?mock=1&tenant=demo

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
- **Real-Time Updates**: WebSocket integration
- **File Upload**: Document and image uploads
- **Voice Input**: Speech-to-text integration
- **Multi-Language**: Internationalization support
- **Advanced Theming**: More customization options

### Technical Improvements
- **PWA Support**: Progressive Web App features
- **Offline Support**: Offline functionality
- **Performance**: Further optimization
- **Testing**: Comprehensive test coverage
- **Monitoring**: Application monitoring

---

*This document provides comprehensive context for AI agents working on the hosted chat application. For project-wide context, refer to the root AGENTS.md file.*
