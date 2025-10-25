import axios from 'axios'
import type { User, Tenant, TenantCreationForm, SlugValidationResponse } from '../types'

// Get API base URL from environment or use default
const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:3000/api/v1'

// Create axios instance
const api = axios.create({
  baseURL: API_BASE,
  headers: {
    'Content-Type': 'application/json',
  },
})

// Add auth token to requests
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('auth_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

// Handle auth errors
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Redirect to Auth0 login
      const auth0Domain = import.meta.env.VITE_AUTH0_DOMAIN || 'dev-k5zxibxw1zo6iimq.us.auth0.com'
      const auth0ClientId = import.meta.env.VITE_AUTH0_CLIENT_ID || 'OQJ90E2ZyWurJS7QEvEtJmG5xF2v3w73'
      const redirectUri = encodeURIComponent(window.location.origin + '/callback')

      window.location.href = `https://${auth0Domain}/authorize?response_type=code&client_id=${auth0ClientId}&redirect_uri=${redirectUri}&scope=openid profile email`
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
    const response = await api.post('/auth/login', {
      user_info: auth0User
    }, {
      headers: {
        Authorization: `Bearer ${auth0Token}`
      }
    })
    return response.data
  }
}

export const tenantApi = {
  async createTenant(form: TenantCreationForm): Promise<Tenant> {
    const response = await api.post('/tenant_creation/create', form)
    return response.data.tenant
  },

  async validateSlug(slug: string): Promise<SlugValidationResponse> {
    const response = await api.get('/tenant_creation/validate_slug', {
      params: { slug }
    })
    return response.data
  }
}

export default api
