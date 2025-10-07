import type { QueryRequest, QueryResponse, WidgetConfig, RuntimeConfig } from '@/lib/types'
import { QueryResponseSchema, WidgetConfigSchema } from '@/lib/types'

/**
 * Base API client with common functionality
 */
class ApiClient {
  private baseUrl: string
  private defaultHeaders: Record<string, string>

  constructor(baseUrl: string, defaultHeaders: Record<string, string> = {}) {
    this.baseUrl = baseUrl
    this.defaultHeaders = {
      'Content-Type': 'application/json',
      ...defaultHeaders,
    }
  }

  private async request<T>(
    endpoint: string,
    options: RequestInit = {}
  ): Promise<T> {
    const url = `${this.baseUrl}${endpoint}`
    const config: RequestInit = {
      ...options,
      headers: {
        ...this.defaultHeaders,
        ...options.headers,
      },
    }

    try {
      const response = await fetch(url, config)

      if (!response.ok) {
        const errorText = await response.text()
        throw new Error(`HTTP ${response.status}: ${errorText}`)
      }

      return await response.json()
    } catch (error) {
      if (error instanceof Error) {
        throw new Error(`API request failed: ${error.message}`)
      }
      throw new Error('API request failed: Unknown error')
    }
  }

  async get<T>(endpoint: string, headers?: Record<string, string>): Promise<T> {
    return this.request<T>(endpoint, { method: 'GET', headers })
  }

  async post<T>(
    endpoint: string,
    data?: any,
    headers?: Record<string, string>
  ): Promise<T> {
    return this.request<T>(endpoint, {
      method: 'POST',
      body: data ? JSON.stringify(data) : undefined,
      headers,
    })
  }

  async put<T>(
    endpoint: string,
    data?: any,
    headers?: Record<string, string>
  ): Promise<T> {
    return this.request<T>(endpoint, {
      method: 'PUT',
      body: data ? JSON.stringify(data) : undefined,
      headers,
    })
  }

  async delete<T>(endpoint: string, headers?: Record<string, string>): Promise<T> {
    return this.request<T>(endpoint, { method: 'DELETE', headers })
  }
}

/**
 * Chat API service
 */
export class ChatApiService {
  private client: ApiClient

  constructor(config: RuntimeConfig) {
    this.client = new ApiClient(config.apiBase, {
      'X-NONFAQS-PUBKEY': config.pubKey,
    })
  }

  /**
   * Send a query to the chat API
   */
  async query(question: string, tenantId: string, sessionId?: string): Promise<any> {
    const requestBody: any = {
      tenant_id: tenantId,
      question: question.trim(),
    }

    if (sessionId) {
      requestBody.session_id = sessionId
    }

    const data = await this.client.post<any>('/chat/query', requestBody)
    return data
  }

  /**
   * Get conversation history
   */
  async getConversation(sessionId: string): Promise<any> {
    const data = await this.client.get<any>(`/chat/conversation/${sessionId}`)
    return data
  }

  /**
   * Test API connectivity
   */
  async testConnection(tenantId: string): Promise<boolean> {
    try {
      await this.query('test', tenantId)
      return true
    } catch {
      return false
    }
  }
}

/**
 * Widget configuration API service
 */
export class WidgetConfigApiService {
  private client: ApiClient

  constructor(config: RuntimeConfig) {
    this.client = new ApiClient(config.apiBase)
  }

  /**
   * Get widget configuration for a tenant
   */
  async getConfig(tenantId: string): Promise<WidgetConfig> {
    const data = await this.client.get<WidgetConfig>(`/widget_config?tenant_id=${tenantId}`)
    return WidgetConfigSchema.parse(data)
  }

  /**
   * Update widget configuration for a tenant
   */
  async updateConfig(tenantId: string, config: Partial<WidgetConfig>): Promise<WidgetConfig> {
    const data = await this.client.put<WidgetConfig>(
      `/widget_config?tenant_id=${tenantId}`,
      { widget_config: config }
    )
    return WidgetConfigSchema.parse(data)
  }
}

/**
 * Tenant API service
 */
export class TenantApiService {
  private client: ApiClient

  constructor(config: RuntimeConfig) {
    this.client = new ApiClient(config.apiBase, {
      'X-NONFAQS-PUBKEY': config.pubKey,
    })
  }

  /**
   * Get tenant information by slug
   */
  async getTenantBySlug(slug: string): Promise<any> {
    return this.client.get(`/tenants/${slug}`)
  }

  /**
   * Validate tenant and API key combination
   */
  async validateTenant(tenantId: string, pubKey: string): Promise<boolean> {
    try {
      // Use the correct endpoint structure
      await this.client.get(`/tenants/${tenantId}/validate?pubkey=${pubKey}`)
      return true
    } catch {
      return false
    }
  }
}

/**
 * Main API service that combines all services
 */
export class ApiService {
  public chat: ChatApiService
  public widgetConfig: WidgetConfigApiService
  public tenant: TenantApiService

  constructor(config: RuntimeConfig) {
    this.chat = new ChatApiService(config)
    this.widgetConfig = new WidgetConfigApiService(config)
    this.tenant = new TenantApiService(config)
  }
}

/**
 * Create API service instance
 */
export function createApiService(config: RuntimeConfig): ApiService {
  return new ApiService(config)
}
