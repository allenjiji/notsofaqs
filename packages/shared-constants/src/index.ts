// Base domains for different environments
export const BASE_DOMAIN_DEV = 'localhost:3000'
export const BASE_DOMAIN_PROD = 'getaskaway.com'

// Subdomains that are reserved and cannot be used by tenants
export const RESERVED_SUBDOMAINS = [
  'admin',
  'www',
  'api',
  // localchat, the free on-device tool, is served from local.getaskaway.com
  'local'
] as const

/**
 * Get the base domain based on the current environment
 * @returns The appropriate base domain for the current environment
 */
export function getBaseDomain(): string {
  if (typeof window === 'undefined') {
    // Server-side rendering or Node.js environment
    return BASE_DOMAIN_PROD
  }

  const hostname = window.location.hostname

  // Development environment
  if (hostname === 'localhost' || hostname.includes('.localhost')) {
    return BASE_DOMAIN_DEV
  }

  // Production environment
  return BASE_DOMAIN_PROD
}

/**
 * Check if a subdomain is reserved
 * @param slug - The subdomain slug to check
 * @returns True if the subdomain is reserved
 */
export function isReservedSubdomain(slug: string): boolean {
  if (!slug) return false
  return RESERVED_SUBDOMAINS.includes(slug.toLowerCase() as any)
}

/**
 * Get the full URL for a tenant subdomain
 * @param tenantSlug - The tenant's subdomain slug
 * @param path - Optional path to append
 * @returns The full URL for the tenant
 */
export function getTenantUrl(tenantSlug: string, path: string = ''): string {
  const baseDomain = getBaseDomain()
  const protocol = baseDomain === BASE_DOMAIN_DEV ? 'http' : 'https'
  const fullPath = path ? `/${path.replace(/^\//, '')}` : ''

  return `${protocol}://${tenantSlug}.${baseDomain}${fullPath}`
}

/**
 * Get the admin dashboard URL
 * @param path - Optional path to append
 * @returns The full URL for the admin dashboard
 */
export function getAdminUrl(path: string = ''): string {
  const baseDomain = getBaseDomain()
  const protocol = baseDomain === BASE_DOMAIN_DEV ? 'http' : 'https'
  const fullPath = path ? `/${path.replace(/^\//, '')}` : ''

  return `${protocol}://admin.${baseDomain}${fullPath}`
}

/**
 * Extract tenant slug from current URL
 * @returns The tenant slug if found, null otherwise
 */
export function extractTenantFromUrl(): string | null {
  if (typeof window === 'undefined') {
    return null
  }

  const hostname = window.location.hostname

  // Development environment - localhost subdomains
  if (hostname.includes('.localhost')) {
    const subdomain = hostname.split('.localhost')[0]
    if (subdomain && subdomain !== 'www' && !isReservedSubdomain(subdomain)) {
      return subdomain
    }
  }

  // Production environment - getaskaway.com subdomains
  if (hostname.includes('.getaskaway.com')) {
    const subdomain = hostname.split('.getaskaway.com')[0]
    if (subdomain && subdomain !== 'www' && !isReservedSubdomain(subdomain)) {
      return subdomain
    }
  }

  return null
}

/**
 * Check if the current URL is the admin dashboard
 * @returns True if currently on admin dashboard
 */
export function isAdminDashboard(): boolean {
  if (typeof window === 'undefined') {
    return false
  }

  const hostname = window.location.hostname
  return hostname === 'admin.localhost' || hostname === 'admin.getaskaway.com'
}

/**
 * Check if the current URL is the main domain (not a subdomain)
 * @returns True if on main domain
 */
export function isMainDomain(): boolean {
  if (typeof window === 'undefined') {
    return false
  }

  const hostname = window.location.hostname
  return hostname === 'localhost' || hostname === 'getaskaway.com'
}
