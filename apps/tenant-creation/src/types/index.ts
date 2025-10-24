export interface User {
  id: string
  email: string
  first_name: string
  last_name: string
  role: 'admin' | 'tenant_user'
  tenant?: Tenant
}

export interface Tenant {
  id: string
  slug: string
  name: string
  plan: string
  status: string
  primary_color: string
  logo_url?: string
  domain_whitelist?: string[]
  created_at: string
  updated_at: string
}

export interface TenantCreationForm {
  slug: string
  name: string
  primary_color: string
}

export interface ApiResponse<T> {
  data?: T
  error?: string
  errors?: string[]
}

export interface SlugValidationResponse {
  valid: boolean
  error?: string
  message?: string
}

