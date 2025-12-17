import axios from 'axios'
import type { User, Tenant, TenantCreationForm, SlugValidationResponse } from '../types'

// Determine API base URL based on environment
let API_BASE: string

// Priority 1: Use explicit environment variable if set
if (import.meta.env.VITE_API_BASE_URL) {
  API_BASE = import.meta.env.VITE_API_BASE_URL
}
// Priority 2: For localhost development
else if (
  window.location.hostname.includes('localhost') ||
  window.location.hostname.includes('localdomain')
) {
  API_BASE = `http://${window.location.hostname}:3000/api/v1`
}
// Priority 3: For production getaskaway.com subdomains
else if (window.location.hostname.includes('getaskaway.com')) {
  API_BASE = `https://${window.location.hostname}/api/v1`
}
// Priority 4: Default fallback
else {
  API_BASE = 'https://getaskaway.com/api/v1'
}

// Debug logging for troubleshooting
console.log('Tenant Creation API Configuration:', {
  hostname: window.location.hostname,
  viteApiBaseUrl: import.meta.env.VITE_API_BASE_URL,
  resolvedBaseUrl: API_BASE,
  isDev: import.meta.env.DEV,
})

// Create axios instance
const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Add auth token to requests
api.interceptors.request.use(config => {
  const token = localStorage.getItem('auth_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// Handle auth errors
api.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      // Redirect to Auth0 login
      const auth0Domain = import.meta.env.VITE_AUTH0_DOMAIN
      const auth0ClientId = import.meta.env.VITE_AUTH0_CLIENT_ID
      const redirectUri = encodeURIComponent(window.location.origin + '/callback')

      if (auth0Domain && auth0ClientId) {
        window.location.href = `https://${auth0Domain}/authorize?response_type=code&client_id=${auth0ClientId}&redirect_uri=${redirectUri}&scope=openid profile email`
      } else {
        console.error('Auth0 configuration missing for redirect')
      }
    }
    return Promise.reject(error)
  }
)

export const authApi = {
  async getMe(token?: string): Promise<{ user: User; tenant?: any }> {
    const headers = token ? { Authorization: `Bearer ${token}` } : {}
    const response = await api.get('/auth/me', { headers })
    return response.data
  },

  async loginWithAuth0(auth0Token: string, auth0User: any): Promise<{ user: User; token: string }> {
    const response = await api.post(
      '/auth/login',
      {
        user_info: auth0User,
      },
      {
        headers: {
          Authorization: `Bearer ${auth0Token}`,
        },
      }
    )
    return response.data
  },
}

export const tenantApi = {
  async createTenant(form: TenantCreationForm): Promise<Tenant> {
    const response = await api.post('/tenant_creation/create', form)
    return response.data.tenant
  },

  async validateSlug(slug: string): Promise<SlugValidationResponse> {
    const response = await api.get('/tenant_creation/validate_slug', {
      params: { slug },
    })
    return response.data
  },
}

export default api
