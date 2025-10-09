export interface User {
  id: number
  email: string
  first_name: string
  last_name: string
  full_name: string
  role: 'admin' | 'tenant_user'
  active: boolean
  tenant_id: number | null
  auth0_id?: string
  auth0_picture?: string
  created_at: string
}

export interface Tenant {
  id: number
  slug: string
  name: string
  plan: string | null
  status: string | null
  primary_color: string
  logo_url: string | null
  domain_whitelist: string[] | null
  created_at: string
  updated_at: string
}

export interface KBSource {
  id: number
  kind: string
  url: string | null
  filename: string | null
  display_name: string | null
  metadata: any
  status: string
  last_ingested_at: string | null
  error: string | null
  created_at: string
  updated_at: string
}

export interface WidgetConfig {
  id: number
  tenant_id: number
  theme: string
  position: string
  primary_color: string
  secondary_color: string
  button_text: string
  welcome_message: string
  created_at: string
  updated_at: string
}

export interface Conversation {
  id: number
  tenant_id: number
  source: string
  user_session_id: string
  pubkey_used: string
  created_at: string
  updated_at: string
}

export interface Message {
  id: number
  conversation_id: number
  role: 'user' | 'assistant'
  content: string
  citations: any
  created_at: string
  updated_at: string
}

export interface DashboardStats {
  kb_sources_count: number
  conversations_count: number
  messages_count: number
  api_keys_count: number
}


export interface LoginRequest {
  user_info: any
}

export interface LoginResponse {
  user: User
  token: string
}

export interface ApiResponse<T> {
  data: T
  message?: string
}

export interface PaginatedResponse<T> {
  data: T[]
  pagination: {
    current_page: number
    per_page: number
    total_count: number
    total_pages: number
  }
}
