import axios, { type AxiosInstance, type AxiosResponse } from 'axios'
import type {
  User,
  Tenant,
  KBSource,
  WidgetConfig,
  DashboardStats,
  LoginRequest,
  LoginResponse,
  ApiResponse,
  PaginatedResponse,
} from '@/types'

class ApiClient {
  private client: AxiosInstance

  constructor() {
    // Determine API base URL based on environment
    let baseURL: string

    // Priority 1: Use explicit environment variable if set
    if (import.meta.env.VITE_API_BASE_URL) {
      baseURL = import.meta.env.VITE_API_BASE_URL
    }
    // Priority 2: For localhost development
    else if (window.location.hostname.includes('localhost')) {
      baseURL = `http://${window.location.hostname}:3000/api/v1`
    }
    // Priority 3: For production getaskaway.com subdomains
    else if (window.location.hostname.includes('getaskaway.com')) {
      baseURL = `https://${window.location.hostname}/api/v1`
    }
    // Priority 4: Default fallback
    else {
      baseURL = 'https://getaskaway.com/api/v1'
    }

    // Debug logging for troubleshooting
    console.log('API Client Configuration:', {
      hostname: window.location.hostname,
      viteApiBaseUrl: import.meta.env.VITE_API_BASE_URL,
      resolvedBaseUrl: baseURL,
      isDev: import.meta.env.DEV,
    })

    this.client = axios.create({
      baseURL,
      headers: {
        'Content-Type': 'application/json',
      },
    })

    // Add request interceptor to include auth token
    this.client.interceptors.request.use(config => {
      const token = localStorage.getItem('auth_token')
      if (token) {
        config.headers.Authorization = `Bearer ${token}`
      }
      return config
    })

    // Add response interceptor to handle auth errors
    this.client.interceptors.response.use(
      response => response,
      error => {
        if (error.response?.status === 401) {
          localStorage.removeItem('auth_token')
          window.location.href = '/login'
        }
        return Promise.reject(error)
      }
    )
  }

  // Auth endpoints
  async loginWithAuth0(auth0Token: string, auth0User: any): Promise<LoginResponse> {
    const response: AxiosResponse<LoginResponse> = await this.client.post(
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
  }

  async logout(): Promise<void> {
    await this.client.post('/auth/logout')
  }

  async me(): Promise<{ user: User; tenant: Tenant | null }> {
    const response: AxiosResponse<{ user: User; tenant: Tenant | null }> =
      await this.client.get('/auth/me')
    return response.data
  }

  // Tenant dashboard endpoints
  async getDashboard(): Promise<{
    tenant: Tenant
    stats: DashboardStats
    recent_conversations: any[]
    widget_config: WidgetConfig
  }> {
    const response = await this.client.get('/tenant_dashboard/dashboard')
    return response.data
  }

  async getKBSources(): Promise<{ kb_sources: KBSource[] }> {
    const response = await this.client.get('/tenant_dashboard/kb_sources')
    return response.data
  }

  async createKBSource(kbSource: Partial<KBSource>): Promise<{ kb_source: KBSource }> {
    const response = await this.client.post('/tenant_dashboard/kb_sources', { kb_source: kbSource })
    return response.data
  }

  async deleteKBSource(id: number): Promise<void> {
    await this.client.delete(`/tenant_dashboard/kb_sources/${id}`)
  }

  async ingestKBSource(id: number): Promise<void> {
    await this.client.post(`/tenant_dashboard/kb_sources/${id}/ingest`)
  }

  async getWidgetConfig(): Promise<{ widget_config: WidgetConfig }> {
    const response = await this.client.get('/tenant_dashboard/widget_config')
    return response.data
  }

  async updateWidgetConfig(
    config: Partial<WidgetConfig>
  ): Promise<{ widget_config: WidgetConfig }> {
    const response = await this.client.put('/tenant_dashboard/widget_config', {
      widget_config: config,
    })
    return response.data
  }

  async getWidgetInstallation(): Promise<{
    widget_config: WidgetConfig
    installation_snippets: {
      modal: string
      inline: string
    }
    public_key: string
  }> {
    const response = await this.client.get('/tenant_dashboard/widget_config/installation')
    return response.data
  }

  // Sessions endpoints
  async getSessions(): Promise<{ sessions: any[] }> {
    const response = await this.client.get('/tenant_dashboard/sessions')
    return response.data
  }

  async getSessionMessages(sessionId: string): Promise<{ messages: any[] }> {
    const response = await this.client.get(`/tenant_dashboard/sessions/${sessionId}`)
    return response.data
  }
}

export const api = new ApiClient()
