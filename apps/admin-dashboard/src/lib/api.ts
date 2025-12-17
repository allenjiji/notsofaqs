import axios, { type AxiosInstance, type AxiosResponse } from 'axios'
import type {
  User,
  Tenant,
  ApiKey,
  KBSource,
  Conversation,
  AnalyticsData,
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
    else if (
      window.location.hostname.includes('localhost') ||
      window.location.hostname.includes('localdomain')
    ) {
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

    // Add auth token to requests
    this.client.interceptors.request.use(config => {
      const token = localStorage.getItem('auth_token')
      if (token) {
        config.headers.Authorization = `Bearer ${token}`
      }
      return config
    })

    // Handle auth errors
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
  async loginWithAuth0(auth0Token: string, auth0User: any): Promise<{ user: User; token: string }> {
    const response = await this.client.post(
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

  async me(): Promise<User> {
    const response = await this.client.get('/auth/me')
    return response.data.user
  }

  // Tenant endpoints
  async getTenants(page = 1, perPage = 10): Promise<PaginatedResponse<Tenant>> {
    const response = await this.client.get(`/admin/tenants?page=${page}&per_page=${perPage}`)
    // Transform the response to match expected format
    return {
      data: response.data.tenants,
      pagination: response.data.pagination,
    }
  }

  async getTenant(id: number): Promise<Tenant> {
    const response = await this.client.get(`/admin/tenants/${id}`)
    return response.data
  }

  async createTenant(tenantData: Partial<Tenant>): Promise<Tenant> {
    const response = await this.client.post('/admin/tenants', { tenant: tenantData })
    return response.data
  }

  async updateTenant(id: number, tenantData: Partial<Tenant>): Promise<Tenant> {
    const response = await this.client.patch(`/admin/tenants/${id}`, { tenant: tenantData })
    return response.data
  }

  async deleteTenant(id: number): Promise<void> {
    await this.client.delete(`/admin/tenants/${id}`)
  }

  async validateTenantSlug(slug: string): Promise<{ available: boolean }> {
    const response = await this.client.get(`/admin/tenants/validate_slug?slug=${slug}`)
    return response.data
  }

  // API Keys endpoints
  async getApiKeys(tenantId: number): Promise<ApiKey[]> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/api_keys`)
    return response.data
  }

  async createApiKey(tenantId: number): Promise<ApiKey> {
    const response = await this.client.post(`/admin/tenants/${tenantId}/api_keys`)
    return response.data
  }

  async regenerateApiKey(tenantId: number, keyId: number): Promise<ApiKey> {
    const response = await this.client.post(
      `/admin/tenants/${tenantId}/api_keys/${keyId}/regenerate`
    )
    return response.data
  }

  async revokeApiKey(tenantId: number, keyId: number): Promise<void> {
    await this.client.delete(`/admin/tenants/${tenantId}/api_keys/${keyId}`)
  }

  // KB Sources endpoints
  async getKBSources(tenantId: number): Promise<KBSource[]> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/kb_sources`)
    return response.data
  }

  async createKBSource(tenantId: number, sourceData: Partial<KBSource>): Promise<KBSource> {
    const response = await this.client.post(`/admin/tenants/${tenantId}/kb_sources`, {
      kb_source: sourceData,
    })
    return response.data
  }

  async deleteKBSource(tenantId: number, sourceId: number): Promise<void> {
    await this.client.delete(`/admin/tenants/${tenantId}/kb_sources/${sourceId}`)
  }

  async ingestKBSource(tenantId: number, sourceId: number): Promise<void> {
    await this.client.post(`/admin/tenants/${tenantId}/kb_sources/${sourceId}/ingest`)
  }

  // Conversations endpoints
  async getConversations(
    tenantId: number,
    page = 1,
    perPage = 10
  ): Promise<PaginatedResponse<Conversation>> {
    const response = await this.client.get(
      `/admin/tenants/${tenantId}/conversations?page=${page}&per_page=${perPage}`
    )
    return response.data
  }

  async getConversation(tenantId: number, conversationId: number): Promise<Conversation> {
    const response = await this.client.get(
      `/admin/tenants/${tenantId}/conversations/${conversationId}`
    )
    return response.data
  }

  async exportConversations(tenantId: number): Promise<Blob> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/conversations/export`, {
      responseType: 'blob',
    })
    return response.data
  }

  // Analytics endpoints
  async getAnalytics(tenantId: number): Promise<AnalyticsData> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/analytics/dashboard`)
    return response.data
  }

  async getConversationsAnalytics(tenantId: number): Promise<any> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/analytics/conversations`)
    return response.data
  }

  async getMessagesAnalytics(tenantId: number): Promise<any> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/analytics/messages`)
    return response.data
  }

  // Platform analytics endpoints
  async getPlatformAnalytics(dateRange?: { from_date?: string; to_date?: string }): Promise<any> {
    const params = new URLSearchParams()
    if (dateRange?.from_date) params.append('from_date', dateRange.from_date)
    if (dateRange?.to_date) params.append('to_date', dateRange.to_date)

    const response = await this.client.get(`/admin/platform/analytics?${params.toString()}`)
    return response.data
  }

  // Enhanced tenant analytics with date range support
  async getTenantAnalytics(
    tenantId: number,
    dateRange?: { from_date?: string; to_date?: string }
  ): Promise<any> {
    const params = new URLSearchParams()
    if (dateRange?.from_date) params.append('from_date', dateRange.from_date)
    if (dateRange?.to_date) params.append('to_date', dateRange.to_date)

    const response = await this.client.get(
      `/admin/tenants/${tenantId}/analytics/dashboard?${params.toString()}`
    )
    return response.data
  }
}

export const api = new ApiClient()
export const analyticsApi = api
