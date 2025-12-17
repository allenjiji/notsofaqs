# Shared Packages - Agent Context Guide

## Overview

The packages directory contains shared libraries and utilities used across the NotSoFAQs platform. Currently, only the `shared-constants` package is implemented.

## Package Structure

```
packages/
└── shared-constants/    # Shared constants and configuration
```

## Package Details

### Shared Constants Package (`packages/shared-constants/`)

#### Purpose
Shared constants, configuration values, and enums used across all applications to ensure consistency.

#### Key Features
- **Type Safety**: TypeScript definitions for all constants
- **Consistency**: Single source of truth for shared values
- **Easy Import**: Simple import statements across apps

#### Usage
```typescript
import { API_ENDPOINTS, TENANT_STATUS, MESSAGE_ROLES } from '@notsofaqs/shared-constants'

// Use constants in any application
const endpoint = API_ENDPOINTS.CHAT_QUERY
const status: TENANT_STATUS = TENANT_STATUS.ACTIVE
```

#### Development
```bash
# Install dependencies
cd packages/shared-constants
npm install

# Build package
npm run build

# Type checking
npm run type-check
```

## Future Packages (Planned but Not Implemented)

The following packages were planned but are not yet implemented:
- **UI Package** - Shared UI components (not implemented)
- **TypeScript Types** - Shared type definitions (not implemented)
- **JavaScript SDK** - Programmatic API client (not implemented)
- **Widget Loader** - Widget embedding utility (not implemented)

These may be implemented in the future as the platform grows.

---

*This document provides context for AI agents working on the shared packages. For project-wide context, refer to the root AGENTS.md file.*
