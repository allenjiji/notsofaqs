# Widget Embed Application - Agent Context Guide

## Overview

The Widget Embed application is a Vue.js-based embeddable chat widget designed to be integrated into external websites. It provides a lightweight, iframe-compatible chat interface that can be easily embedded on any website while maintaining tenant isolation and configuration.

## Architecture

### Core Components

```
src/
├── components/          # Vue components
│   ├── ChatWidget.vue   # Main widget component
│   ├── MessageList.vue  # Message display component
│   ├── InputField.vue   # Message input component
│   ├── HeaderBar.vue    # Widget header
│   ├── MinimizeButton.vue # Minimize/maximize controls
│   └── LoadingSpinner.vue # Loading states
├── lib/                # Core utilities
│   ├── api.ts          # API client configuration
│   ├── config.ts       # Widget configuration
│   ├── theme.ts        # Theme management
│   ├── types.ts        # TypeScript types
│   └── utils.ts        # Utility functions
├── stores/             # Pinia state management
│   ├── chat.ts         # Chat state management
│   ├── widget.ts       # Widget state management
│   └── config.ts       # Configuration state
├── views/              # Page components
│   └── WidgetView.vue  # Main widget view
└── router/             # Vue Router configuration
    └── index.ts        # Route definitions
```

## Key Features

### Embeddable Widget
- **Iframe Compatible**: Designed for iframe embedding
- **Lightweight**: Minimal bundle size for fast loading
- **Responsive**: Adapts to container size
- **Cross-Origin**: Secure cross-origin communication

### Tenant Integration
- **Tenant Detection**: Automatic tenant identification
- **API Key Authentication**: Secure tenant authentication
- **Configuration Loading**: Dynamic widget configuration
- **Theme Application**: Tenant-specific theming

### Chat Functionality
- **Real-Time Messaging**: Live chat interface
- **Message History**: Conversation persistence
- **Citation Support**: Source citations with links
- **Loading States**: Smooth user experience

### Widget Controls
- **Minimize/Maximize**: Collapsible widget interface
- **Position Control**: Configurable widget positioning
- **Size Control**: Responsive sizing options
- **Close Button**: Widget dismissal option

## State Management

### Chat Store (`stores/chat.ts`)
Manages chat-related state and operations:

```typescript
interface ChatState {
  messages: Message[]
  currentMessage: string
  loading: boolean
  error: string | null
  sessionId: string
  conversationId: string | null
}

interface Message {
  id: string
  role: 'user' | 'assistant'
  content: string
  timestamp: string
  citations?: Citation[]
}
```

#### Key Actions
- `sendMessage()`: Send message to API
- `loadMessages()`: Load conversation history
- `clearChat()`: Clear chat history
- `handleError()`: Handle API errors

### Widget Store (`stores/widget.ts`)
Manages widget state and behavior:

```typescript
interface WidgetState {
  isMinimized: boolean
  isVisible: boolean
  position: WidgetPosition
  size: WidgetSize
  theme: WidgetTheme
}

interface WidgetPosition {
  bottom: string
  right: string
}

interface WidgetSize {
  width: string
  height: string
}
```

#### Key Actions
- `toggleMinimize()`: Toggle widget minimize state
- `setPosition()`: Set widget position
- `setSize()`: Set widget dimensions
- `showWidget()`: Show widget interface
- `hideWidget()`: Hide widget interface

### Config Store (`stores/config.ts`)
Manages widget configuration:

```typescript
interface ConfigState {
  tenantId: string
  apiKey: string
  config: WidgetConfig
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
  position: 'bottom-right' | 'bottom-left' | 'top-right' | 'top-left'
  size: 'small' | 'medium' | 'large'
}
```

#### Key Actions
- `loadConfig()`: Load widget configuration
- `applyTheme()`: Apply theme configuration
- `updateConfig()`: Update configuration
- `validateConfig()`: Validate configuration

## API Integration

### API Client (`lib/api.ts`)
Lightweight API client for widget communication:

```typescript
class WidgetApiClient {
  private baseURL: string
  private apiKey: string
  private tenantId: string

  async sendMessage(message: string, sessionId?: string): Promise<ChatResponse>
  async loadConversation(sessionId: string): Promise<Conversation>
  async getWidgetConfig(): Promise<WidgetConfig>
  async validateTenant(): Promise<boolean>
}
```

### API Endpoints
The widget communicates with the Rails API:

#### Chat
```
POST /api/v1/chat/query
GET  /api/v1/chat/conversation/:session_id
```

#### Configuration
```
GET /api/v1/widget_config?tenant_id=:tenant
```

#### Validation
```
GET /api/v1/tenants/:tenant/validate?pubkey=:key
```

## Widget Integration

### Embedding Methods

#### Iframe Embedding
```html
<iframe
  src="https://widget.notsofaq.com/embed?tenant=demo&pubkey=pub_demo"
  width="400"
  height="600"
  frameborder="0"
  allowtransparency="true">
</iframe>
```

#### JavaScript Integration
```html
<script src="https://widget.notsofaq.com/loader.js"></script>
<script>
  NotSoFAQs.init({
    tenant: 'demo',
    pubkey: 'pub_demo',
    container: '#chat-widget',
    position: 'bottom-right'
  });
</script>
```

#### Direct Integration
```html
<div id="notsofaqs-widget"
     data-tenant="demo"
     data-pubkey="pub_demo">
</div>
<script src="https://widget.notsofaq.com/embed.js"></script>
```

### Configuration Options
- **Tenant ID**: Required tenant identifier
- **API Key**: Required public API key
- **Position**: Widget positioning (bottom-right, bottom-left, etc.)
- **Size**: Widget size (small, medium, large)
- **Theme**: Custom theme configuration
- **Container**: Target container element

## User Interface

### Widget Layout
The widget provides a compact, user-friendly interface:

- **Header Bar**: Widget title and controls
- **Message Area**: Chat message display
- **Input Area**: Message input and send button
- **Minimize Button**: Collapse/expand widget
- **Close Button**: Dismiss widget (optional)

### Responsive Design
- **Mobile Optimized**: Touch-friendly interface
- **Adaptive Sizing**: Responsive to container size
- **Flexible Layout**: Adapts to different screen sizes
- **Touch Gestures**: Mobile gesture support

### Theme System
- **Dynamic Theming**: Runtime theme application
- **Color Customization**: Primary and secondary colors
- **Logo Integration**: Custom logo display
- **Brand Consistency**: Tenant-specific branding

## Configuration

### Environment Variables
```bash
# API Configuration
VITE_API_BASE_URL=http://localhost:3000/api/v1

# Widget Configuration
VITE_WIDGET_DOMAIN=widget.notsofaq.com
VITE_WIDGET_VERSION=1.0.0

# Development Configuration
VITE_DEV_MODE=true
VITE_DEBUG_MODE=false
```

### Build Configuration
- **Vite**: Modern build tool for fast development
- **TypeScript**: Type-safe development
- **Tailwind CSS**: Utility-first CSS framework
- **Vue 3**: Composition API and modern Vue features
- **Bundle Optimization**: Minimal bundle size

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

### Widget Testing
```bash
# Test widget embedding
# Create test HTML file with iframe
# Test different configurations
# Verify cross-origin functionality
```

### Testing Scenarios
- **Iframe Embedding**: Test iframe integration
- **JavaScript Integration**: Test JS loader
- **Cross-Origin**: Test cross-origin communication
- **Responsive**: Test responsive behavior
- **Theme Application**: Test theme customization

## Security Considerations

### Cross-Origin Security
- **Iframe Sandboxing**: Secure iframe implementation
- **CORS Configuration**: Proper CORS setup
- **Content Security Policy**: CSP compliance
- **XSS Prevention**: Cross-site scripting protection

### API Security
- **API Key Validation**: Secure API key handling
- **Tenant Isolation**: Tenant-scoped access
- **Input Validation**: Request validation
- **HTTPS Enforcement**: Secure communication

### Data Protection
- **Session Management**: Secure session handling
- **Message Encryption**: Encrypted message transmission
- **Privacy Compliance**: GDPR/privacy compliance
- **Audit Logging**: User action logging

## Performance Optimization

### Bundle Optimization
- **Code Splitting**: Route-based code splitting
- **Tree Shaking**: Remove unused code
- **Minification**: Compressed bundle size
- **Asset Optimization**: Optimized images and assets

### Runtime Performance
- **Lazy Loading**: Component lazy loading
- **Virtual Scrolling**: Large message list optimization
- **Debounced Input**: Input debouncing
- **Memory Management**: Proper cleanup

### Loading Performance
- **Fast Initial Load**: Minimal initial bundle
- **Progressive Loading**: Load features on demand
- **Caching**: API response caching
- **CDN Integration**: Content delivery network

## Error Handling

### Error States
- **Network Errors**: API connectivity issues
- **Authentication Errors**: Invalid tenant/API key
- **Configuration Errors**: Widget configuration issues
- **Runtime Errors**: JavaScript runtime errors

### Error Recovery
- **Retry Mechanisms**: Automatic retry for failed requests
- **Fallback States**: Graceful error handling
- **User Feedback**: Clear error messages
- **Debug Information**: Development error details

### Error Reporting
- **Error Logging**: Comprehensive error logging
- **User Feedback**: Error reporting to users
- **Analytics**: Error tracking and analytics
- **Monitoring**: Real-time error monitoring

## Deployment

### Production Build
```bash
# Build for production
npm run build

# Output in dist/ directory
```

### CDN Deployment
```bash
# Deploy to CDN
# Configure CDN for widget assets
# Set up proper caching headers
# Configure HTTPS
```

### Widget Loader
The widget includes a JavaScript loader for easy integration:

```javascript
// Widget loader implementation
window.NotSoFAQs = {
  init: function(config) {
    // Initialize widget with configuration
  },
  show: function() {
    // Show widget
  },
  hide: function() {
    // Hide widget
  },
  destroy: function() {
    // Clean up widget
  }
};
```

## Troubleshooting

### Common Issues
1. **Widget Not Loading**: Check iframe src and CORS
2. **Authentication Errors**: Verify tenant ID and API key
3. **Theme Not Applied**: Check configuration loading
4. **Cross-Origin Issues**: Verify CORS configuration
5. **Responsive Issues**: Check container sizing

### Debug Commands
```bash
# Test widget API
curl -H "X-NONFAQS-PUBKEY: pub_demo" \
     http://localhost:3000/api/v1/tenants/demo/validate

# Check widget configuration
curl -H "X-NONFAQS-PUBKEY: pub_demo" \
     "http://localhost:3000/api/v1/widget_config?tenant_id=demo"

# Test iframe embedding
# Create test HTML file with iframe
```

### Development Tools
- **Browser DevTools**: Widget debugging
- **Network Tab**: API request monitoring
- **Console Logs**: Application logging
- **Iframe Inspector**: Iframe debugging tools

## Future Enhancements

### Planned Features
- **Advanced Customization**: More theme options
- **Multi-Language**: Internationalization support
- **Voice Input**: Speech-to-text integration
- **File Upload**: Document and image uploads
- **Real-Time Updates**: WebSocket integration

### Technical Improvements
- **PWA Support**: Progressive Web App features
- **Offline Support**: Offline functionality
- **Performance**: Further optimization
- **Testing**: Comprehensive test coverage
- **Monitoring**: Application monitoring

### Integration Improvements
- **More Platforms**: Additional platform support
- **SDK Development**: Native SDKs for mobile
- **API Enhancements**: More API options
- **Analytics**: Enhanced analytics integration

---

*This document provides comprehensive context for AI agents working on the widget embed application. For project-wide context, refer to the root AGENTS.md file.*
