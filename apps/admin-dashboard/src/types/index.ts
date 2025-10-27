export interface User {
  id: number
  email: string
  first_name: string
  last_name: string
  full_name: string
  role: 'admin' | 'tenant_user'
  active: boolean
  tenant_id?: number
  auth0_id?: string
  auth0_picture?: string
  created_at: string
  last_login_at?: string
}

export interface Tenant {
  id: number
  slug: string
  name: string
  plan: string | null
  status: string | null
  primary_color: string | null
  logo_url: string | null
  domain_whitelist: string[] | null
  created_at: string
  updated_at: string
  api_keys_count: number
  kb_sources_count: number
  conversations_count: number
  messages_count?: number
  widget_config?: WidgetConfig
}

export interface WidgetConfig {
  bubble_text: string
  position: string
  primary_color: string
  secondary_color?: string
  theme?: Record<string, any>
}

export interface ApiKey {
  id: number
  public_key: string
  status: string
  last_used_at: string | null
  created_at: string
  updated_at: string
}

export interface KBSource {
  id: number
  kind: string
  url: string
  filename?: string
  status: string
  last_ingested_at: string | null
  error?: string
  metadata?: Record<string, any>
  created_at: string
  updated_at: string
}

export interface Conversation {
  id: number
  source: string
  user_session_id: string
  pubkey_used: string
  messages_count: number
  created_at: string
  updated_at: string
  last_message_at?: string
}

export interface Message {
  id: number
  role: 'user' | 'assistant'
  content: string
  citations?: any[]
  created_at: string
}

export interface AnalyticsOverview {
  total_conversations: number
  total_messages: number
  active_sources: number
  avg_messages_per_conversation: number
}

export interface AnalyticsData {
  overview: AnalyticsOverview
  conversations: {
    total: number
    by_source: Record<string, number>
    by_day: Record<string, number>
  }
  messages: {
    total: number
    by_role: Record<string, number>
    by_day: Record<string, number>
  }
  top_questions: Array<{
    question: string
    count: number
  }>
  sources: Array<{
    id: number
    kind: string
    url: string
    status: string
    last_ingested_at: string | null
    conversations_count: number
  }>
  daily_activity: Record<string, number>
}

export interface PaginationMeta {
  current_page: number
  total_pages: number
  total_count: number
  per_page: number
}

export interface ApiResponse<T> {
  data?: T
  error?: string
  message?: string
}

export interface PaginatedResponse<T> {
  data: T[]
  pagination: PaginationMeta
}

export interface PlatformAnalytics {
  overview: {
    total_tenants: number
    active_tenants: number
    total_users: number
    total_conversations: number
    total_messages: number
    total_kb_sources: number
    active_kb_sources: number
    avg_messages_per_conversation: number
    recent_signups?: number
  }
  tenant_growth: Record<string, number>
  top_tenants_by_conversations: Array<{
    id: number
    name: string
    slug: string
    conversations_count: number
  }>
  top_tenants_by_kb_sources: Array<{
    id: number
    name: string
    slug: string
    kb_sources_count: number
  }>
}

export interface TenantAnalytics {
  overview: AnalyticsOverview
  conversations: {
    total: number
    by_source: Record<string, number>
    by_day: Record<string, number>
  }
  messages: {
    total: number
    by_role: Record<string, number>
    by_day: Record<string, number>
  }
  top_questions: Array<{
    question: string
    count: number
  }>
  sources: Array<{
    id: number
    kind: string
    url: string
    status: string
    last_ingested_at: string | null
    conversations_count: number
  }>
  daily_activity: Record<string, number>
}
