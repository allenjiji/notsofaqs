# Shared Packages - Agent Context Guide

## Overview

The packages directory contains shared libraries, components, and utilities used across the NotSoFAQs platform. These packages provide common functionality, type definitions, and reusable components to ensure consistency and reduce code duplication across applications.

## Package Structure

### Core Packages

```
packages/
├── ui/                 # Shared UI components
├── ts-types/          # TypeScript type definitions
├── js-sdk/            # JavaScript SDK
└── widget-loader/     # Widget loader utility
```

## Package Details

### UI Package (`packages/ui/`)

#### Purpose
Shared UI components and design system for consistent user interface across all applications.

#### Key Features
- **Design System**: Consistent component library
- **Theme Support**: Centralized theming system
- **Accessibility**: WCAG compliant components
- **Responsive Design**: Mobile-first components

#### Components
```typescript
// Button Component
interface ButtonProps {
  variant: 'primary' | 'secondary' | 'outline' | 'ghost'
  size: 'sm' | 'md' | 'lg'
  disabled?: boolean
  loading?: boolean
  onClick?: () => void
}

// Card Component
interface CardProps {
  title?: string
  subtitle?: string
  children: React.ReactNode
  className?: string
}

// Input Component
interface InputProps {
  type: 'text' | 'email' | 'password' | 'number'
  placeholder?: string
  value: string
  onChange: (value: string) => void
  error?: string
  disabled?: boolean
}

// Modal Component
interface ModalProps {
  isOpen: boolean
  onClose: () => void
  title?: string
  children: React.ReactNode
  size?: 'sm' | 'md' | 'lg' | 'xl'
}
```

#### Usage
```typescript
import { Button, Card, Input, Modal } from '@notsofaqs/ui'

// Use components in any application
<Button variant="primary" size="md" onClick={handleClick}>
  Click me
</Button>
```

#### Development
```bash
# Install dependencies
npm install

# Build package
npm run build

# Run tests
npm run test

# Publish package
npm publish
```

### TypeScript Types Package (`packages/ts-types/`)

#### Purpose
Shared TypeScript type definitions and interfaces used across all applications.

#### Key Types
```typescript
// User Types
export interface User {
  id: string
  email: string
  first_name: string
  last_name: string
  role: 'admin' | 'tenant_user'
  tenant_id?: string
  auth0_id: string
  auth0_picture?: string
  active: boolean
  created_at: string
  updated_at: string
}

// Tenant Types
export interface Tenant {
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

// Chat Types
export interface Message {
  id: string
  role: 'user' | 'assistant'
  content: string
  created_at: string
  citations?: Citation[]
}

export interface Citation {
  id: number
  url: string
  snippet: string
  title?: string
}

export interface Conversation {
  id: string
  tenant_id: string
  session_id: string
  messages: Message[]
  created_at: string
  updated_at: string
}

// Knowledge Base Types
export interface KBSource {
  id: string
  tenant_id: string
  name: string
  url: string
  type: 'url' | 'pdf' | 'markdown'
  status: 'pending' | 'processing' | 'completed' | 'failed'
  created_at: string
  updated_at: string
}

// Widget Configuration Types
export interface WidgetConfig {
  primary_color: string
  secondary_color: string
  logo_url: string
  welcome_message: string
  placeholder_text: string
  show_sources: boolean
  show_typing_indicator: boolean
  position: 'bottom-right' | 'bottom-left' | 'top-right' | 'top-left'
  size: 'small' | 'medium' | 'large'
}

// API Response Types
export interface ApiResponse<T> {
  data: T
  message?: string
  error?: string
}

export interface PaginatedResponse<T> {
  data: T[]
  pagination: PaginationMeta
}

export interface PaginationMeta {
  page: number
  per_page: number
  total_count: number
  total_pages: number
}

// Analytics Types
export interface AnalyticsOverview {
  total_conversations: number
  total_messages: number
  total_users: number
  total_kb_sources: number
}

export interface AnalyticsData {
  date: string
  conversations: number
  messages: number
  users: number
  kb_sources: number
}
```

#### Usage
```typescript
import { User, Tenant, Message, WidgetConfig } from '@notsofaqs/ts-types'

// Use types in any application
const user: User = {
  id: '1',
  email: 'user@example.com',
  // ... other properties
}
```

#### Development
```bash
# Install dependencies
npm install

# Build types
npm run build

# Type checking
npm run type-check

# Publish package
npm publish
```

### JavaScript SDK Package (`packages/js-sdk/`)

#### Purpose
JavaScript SDK for programmatic integration with the NotSoFAQs platform.

#### Key Features
- **API Client**: HTTP client for API communication
- **Authentication**: JWT token management
- **Error Handling**: Comprehensive error handling
- **TypeScript Support**: Full TypeScript definitions

#### API Client
```typescript
class NotSoFAQsSDK {
  constructor(config: SDKConfig) {
    this.apiKey = config.apiKey
    this.tenantId = config.tenantId
    this.baseURL = config.baseURL
  }

  // Chat Methods
  async sendMessage(message: string, sessionId?: string): Promise<ChatResponse>
  async getConversation(sessionId: string): Promise<Conversation>
  async createSession(): Promise<Session>

  // Knowledge Base Methods
  async getKBSources(): Promise<KBSource[]>
  async createKBSource(source: CreateKBSourceData): Promise<KBSource>
  async deleteKBSource(id: string): Promise<void>
  async ingestKBSource(id: string): Promise<void>

  // Widget Configuration Methods
  async getWidgetConfig(): Promise<WidgetConfig>
  async updateWidgetConfig(config: WidgetConfig): Promise<WidgetConfig>

  // Tenant Methods
  async getTenant(): Promise<Tenant>
  async validateTenant(): Promise<boolean>
}
```

#### Configuration
```typescript
interface SDKConfig {
  apiKey: string
  tenantId: string
  baseURL?: string
  timeout?: number
  retries?: number
}
```

#### Usage
```typescript
import { NotSoFAQsSDK } from '@notsofaqs/js-sdk'

// Initialize SDK
const sdk = new NotSoFAQsSDK({
  apiKey: 'pub_demo',
  tenantId: 'demo',
  baseURL: 'https://api.notsofaq.com/api/v1'
})

// Send message
const response = await sdk.sendMessage('Hello, how can I help?')
console.log(response.answer)

// Get knowledge sources
const sources = await sdk.getKBSources()
console.log(sources)
```

#### Development
```bash
# Install dependencies
npm install

# Build SDK
npm run build

# Run tests
npm run test

# Publish package
npm publish
```

### Widget Loader Package (`packages/widget-loader/`)

#### Purpose
Lightweight JavaScript loader for embedding NotSoFAQs widgets on external websites.

#### Key Features
- **Easy Integration**: Simple script tag integration
- **Automatic Loading**: Automatic widget initialization
- **Configuration**: Flexible configuration options
- **Cross-Origin**: Secure cross-origin communication

#### Loader Implementation
```typescript
interface WidgetLoaderConfig {
  tenant: string
  pubkey: string
  container?: string
  position?: 'bottom-right' | 'bottom-left' | 'top-right' | 'top-left'
  size?: 'small' | 'medium' | 'large'
  theme?: Partial<WidgetConfig>
  autoLoad?: boolean
}

class WidgetLoader {
  constructor(config: WidgetLoaderConfig) {
    this.config = config
    this.widget = null
  }

  async load(): Promise<void>
  async show(): Promise<void>
  async hide(): Promise<void>
  async destroy(): Promise<void>
  async updateConfig(config: Partial<WidgetLoaderConfig>): Promise<void>
}
```

#### Global API
```typescript
// Global window object
declare global {
  interface Window {
    NotSoFAQs: {
      init: (config: WidgetLoaderConfig) => Promise<WidgetLoader>
      show: () => void
      hide: () => void
      destroy: () => void
    }
  }
}
```

#### Usage
```html
<!-- Script tag integration -->
<script src="https://widget.notsofaq.com/loader.js"></script>
<script>
  NotSoFAQs.init({
    tenant: 'demo',
    pubkey: 'pub_demo',
    container: '#chat-widget',
    position: 'bottom-right',
    size: 'medium'
  });
</script>
```

#### Development
```bash
# Install dependencies
npm install

# Build loader
npm run build

# Test integration
npm run test:integration

# Publish package
npm publish
```

## Package Management

### Monorepo Structure
The packages are managed as a monorepo with shared dependencies and build processes.

### Build System
- **TypeScript**: Type-safe development
- **Rollup**: Module bundling
- **Jest**: Testing framework
- **ESLint**: Code linting
- **Prettier**: Code formatting

### Versioning
- **Semantic Versioning**: Follow semver for versioning
- **Changelog**: Maintain changelog for each package
- **Release Process**: Automated release process

### Publishing
```bash
# Build all packages
npm run build:all

# Test all packages
npm run test:all

# Publish all packages
npm run publish:all

# Publish specific package
npm run publish:ui
npm run publish:ts-types
npm run publish:js-sdk
npm run publish:widget-loader
```

## Development Workflow

### Local Development
```bash
# Install all dependencies
npm install

# Build all packages
npm run build

# Watch for changes
npm run watch

# Run tests
npm run test
```

### Package Development
```bash
# Work on specific package
cd packages/ui
npm run dev

# Link package for local testing
npm link
cd ../admin-dashboard
npm link @notsofaqs/ui
```

### Testing
```bash
# Unit tests
npm run test:unit

# Integration tests
npm run test:integration

# E2E tests
npm run test:e2e

# Coverage report
npm run test:coverage
```

## Integration

### Application Integration
Each application can import and use the shared packages:

```typescript
// In admin-dashboard
import { Button, Card } from '@notsofaqs/ui'
import { User, Tenant } from '@notsofaqs/ts-types'

// In hosted-chat
import { Message, Conversation } from '@notsofaqs/ts-types'
import { NotSoFAQsSDK } from '@notsofaqs/js-sdk'

// In widget-embed
import { WidgetLoader } from '@notsofaqs/widget-loader'
```

### Dependency Management
```json
{
  "dependencies": {
    "@notsofaqs/ui": "^1.0.0",
    "@notsofaqs/ts-types": "^1.0.0",
    "@notsofaqs/js-sdk": "^1.0.0"
  }
}
```

## Quality Assurance

### Code Quality
- **TypeScript**: Strict type checking
- **ESLint**: Code linting and style enforcement
- **Prettier**: Code formatting
- **Husky**: Git hooks for quality checks

### Testing
- **Unit Tests**: Component and utility testing
- **Integration Tests**: Package integration testing
- **E2E Tests**: End-to-end testing
- **Visual Regression**: UI component testing

### Documentation
- **API Documentation**: Comprehensive API docs
- **Usage Examples**: Code examples and tutorials
- **Migration Guides**: Version migration guides
- **Changelog**: Detailed change logs

## Future Enhancements

### Planned Features
- **More UI Components**: Additional component library
- **Advanced SDK Features**: More SDK functionality
- **Widget Customization**: Enhanced widget options
- **Performance Optimization**: Bundle size optimization

### Technical Improvements
- **Tree Shaking**: Better tree shaking support
- **Bundle Analysis**: Bundle size analysis
- **Performance Monitoring**: Performance tracking
- **Automated Testing**: CI/CD integration

---

*This document provides comprehensive context for AI agents working on the shared packages. For project-wide context, refer to the root AGENTS.md file.*
