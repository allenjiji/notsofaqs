import type { RuntimeConfig } from './types'

/**
 * Environment configuration
 */
export const ENV_CONFIG = {
  // API Configuration
  API_BASE_URL: import.meta.env.VITE_API_BASE,

  // Development settings
  IS_DEVELOPMENT: import.meta.env.DEV,
  IS_PRODUCTION: import.meta.env.PROD,

  // Default values
  DEFAULT_TENANT: import.meta.env.VITE_DEFAULT_TENANT,
  DEFAULT_PUBKEY: import.meta.env.VITE_DEFAULT_PUBKEY,
} as const

/**
 * API Endpoints configuration
 */
export const API_ENDPOINTS = {
  CHAT: {
    QUERY: '/chat/query',
  },
  WIDGET_CONFIG: {
    SHOW: '/widget_config',
    UPDATE: '/widget_config',
  },
  TENANT: {
    VALIDATE: '/tenants/:id/validate',
    SHOW: '/tenants/:id',
  },
  KB_SOURCES: {
    INDEX: '/kb_sources',
    CREATE: '/kb_sources',
    DESTROY: '/kb_sources/:id',
    INGEST: '/kb_sources/:id/ingest',
  },
} as const

/**
 * URL patterns for tenant mapping
 */
export const URL_PATTERNS = {
  // Extract tenant from subdomain: tenant.morethanfaqs.com
  SUBDOMAIN: /^https?:\/\/([^.]+)\./,

  // Extract tenant from path: morethanfaqs.com/c/tenant
  PATH: /^https?:\/\/[^\/]+\/c\/([^\/]+)/,

  // Extract tenant from query param: morethanfaqs.com/chat?tenant=tenant
  QUERY_PARAM: /[?&]tenant=([^&]+)/,
} as const

/**
 * Get runtime configuration from environment and URL params
 */
export function getRuntimeConfig(): RuntimeConfig {
  const urlParams = getUrlParams()

  // Try to extract tenant from URL if not provided in params
  const tenantFromUrl = extractTenantFromUrl()
  const tenant = urlParams.tenant || tenantFromUrl || ENV_CONFIG.DEFAULT_TENANT

  // Use relative API path since the app is served from the same domain
  // Force relative path to avoid cross-origin issues with subdomains
  let apiBase = '/api/v1'

  // For production subdomains, use full URL to avoid CORS issues
  if (window.location.hostname.includes('getaskaway.com')) {
    apiBase = `https://${window.location.hostname}/api/v1`
  }

  const config = {
    apiBase,
    tenant,
    pubKey: urlParams.pubkey || `pub_${tenant}`,
    mock: urlParams.mock,
  }


  return config
}

/**
 * Extract tenant from current URL using various patterns
 */
export function extractTenantFromUrl(): string | null {
  const url = window.location.href
  const hostname = window.location.hostname

  // Priority 1: Try localhost subdomain pattern (development)
  if (hostname.includes('.localhost')) {
    const subdomain = hostname.split('.localhost')[0]
    if (subdomain && subdomain !== 'www' && subdomain !== 'localhost') {
      return subdomain
    }
  }

  // Priority 2: Try new production subdomain pattern (getaskaway.com)
  if (hostname.includes('.getaskaway.com')) {
    const subdomain = hostname.split('.getaskaway.com')[0]
    if (subdomain && subdomain !== 'www' && !['app', 'platform', 'dashboard', 'api', 'admin'].includes(subdomain)) {
      return subdomain
    }
  }

  // Priority 3: Try legacy production subdomain pattern (morethanfaqs.com)
  if (hostname.includes('.morethanfaqs.com')) {
    const subdomain = hostname.split('.morethanfaqs.com')[0]
    if (subdomain && subdomain !== 'www' && !['app', 'platform', 'dashboard', 'api'].includes(subdomain)) {
      return subdomain
    }
  }

  // Priority 4: Try generic subdomain pattern
  const subdomainMatch = url.match(URL_PATTERNS.SUBDOMAIN)
  if (subdomainMatch && subdomainMatch[1] !== 'www') {
    return subdomainMatch[1] || null
  }

  // Priority 5: Try path pattern
  const pathMatch = url.match(URL_PATTERNS.PATH)
  if (pathMatch) {
    return pathMatch[1] || null
  }

  // Priority 6: Try query param pattern (development fallback)
  const queryMatch = url.match(URL_PATTERNS.QUERY_PARAM)
  if (queryMatch) {
    return queryMatch[1] || null
  }

  return null
}

/**
 * Get URL parameters for dev mode
 */
export function getUrlParams() {
  const params = new URLSearchParams(window.location.search)
  return {
    tenant: params.get('tenant') || ENV_CONFIG.DEFAULT_TENANT,
    pubkey: params.get('pubkey') || ENV_CONFIG.DEFAULT_PUBKEY,
    q: params.get('q') || '',
    mock: params.get('mock') === '1',
    dev: params.get('dev') === '1',
    devTheme: params.get('devTheme') === '1',
  }
}

/**
 * Get initial question from URL
 */
export function getInitialQuestion(): string {
  const params = new URLSearchParams(window.location.search)
  return params.get('q') || ''
}

/**
 * Check if dev mode is enabled
 */
export function isDevMode(): boolean {
  const params = new URLSearchParams(window.location.search)
  return params.get('dev') === '1'
}

/**
 * Check if dev theme mode is enabled
 */
export function isDevThemeMode(): boolean {
  const params = new URLSearchParams(window.location.search)
  return params.get('devTheme') === '1'
}
