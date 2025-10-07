import axios, { type AxiosInstance, type AxiosResponse } from 'axios'
import type {
  User,
  Tenant,
  ApiKey,
  KBSource,
  Conversation,
  AnalyticsData,
  ApiResponse,
  PaginatedResponse
} from '@/types'

class ApiClient {
  private client: AxiosInstance

  constructor() {
    this.client = axios.create({
      baseURL: import.meta.env.VITE_API_BASE || 'http://localhost:3000/api/v1',
      headers: {
        'Content-Type': 'application/json',
      },
    })

    // Add auth token to requests
    this.client.interceptors.request.use((config) => {
      const token = localStorage.getItem('auth_token')
      if (token) {
        config.headers.Authorization = `Bearer ${token}`
      }
      return config
    })

    // Handle auth errors
    this.client.interceptors.response.use(
      (response) => response,
      (error) => {
        if (error.response?.status === 401) {
          localStorage.removeItem('auth_token')
          window.location.href = '/login'
        }
        return Promise.reject(error)
      }
    )
  }

  // Auth endpoints
  async login(email: string, password: string): Promise<{ user: User; token: string }> {
    const response = await this.client.post('/auth/login', {
      user: { email, password }
    })
    return response.data
  }

  async register(userData: Partial<User> & { password: string; password_confirmation: string }): Promise<{ user: User; token: string }> {
    const response = await this.client.post('/auth/register', {
      user: userData
    })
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
      pagination: response.data.pagination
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
    const response = await this.client.post(`/admin/tenants/${tenantId}/api_keys/${keyId}/regenerate`)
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
    const response = await this.client.post(`/admin/tenants/${tenantId}/kb_sources`, { kb_source: sourceData })
    return response.data
  }

  async deleteKBSource(tenantId: number, sourceId: number): Promise<void> {
    await this.client.delete(`/admin/tenants/${tenantId}/kb_sources/${sourceId}`)
  }

  async ingestKBSource(tenantId: number, sourceId: number): Promise<void> {
    await this.client.post(`/admin/tenants/${tenantId}/kb_sources/${sourceId}/ingest`)
  }

  // Conversations endpoints
  async getConversations(tenantId: number, page = 1, perPage = 10): Promise<PaginatedResponse<Conversation>> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/conversations?page=${page}&per_page=${perPage}`)
    return response.data
  }

  async getConversation(tenantId: number, conversationId: number): Promise<Conversation> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/conversations/${conversationId}`)
    return response.data
  }

  async exportConversations(tenantId: number): Promise<Blob> {
    const response = await this.client.get(`/admin/tenants/${tenantId}/conversations/export`, {
      responseType: 'blob'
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
}

export const api = new ApiClient()
