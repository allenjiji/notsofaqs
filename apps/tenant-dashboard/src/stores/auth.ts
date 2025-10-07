import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { api } from '@/lib/api'
import type { User, Tenant, LoginRequest } from '@/types'

export const useAuthStore = defineStore('auth', () => {
  // State
  const user = ref<User | null>(null)
  const tenant = ref<Tenant | null>(null)
  const token = ref<string | null>(localStorage.getItem('auth_token'))
  const loading = ref(false)

  // Getters
  const isAuthenticated = computed(() => !!user.value && !!token.value)
  const isTenantUser = computed(() => user.value?.role === 'tenant_user')

  // Actions
  async function login(credentials: LoginRequest) {
    loading.value = true
    try {
      const response = await api.login(credentials)
      user.value = response.user
      token.value = response.token
      localStorage.setItem('auth_token', response.token)

      // Load tenant info if user is a tenant user
      if (response.user.role === 'tenant_user') {
        await loadTenantInfo()
      }

      return response
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function logout() {
    try {
      await api.logout()
    } catch (error) {
      console.error('Logout error:', error)
    } finally {
      user.value = null
      tenant.value = null
      token.value = null
      localStorage.removeItem('auth_token')
    }
  }

  async function checkAuth() {
    if (!token.value) return false

    try {
      const response = await api.me()
      user.value = response.user
      tenant.value = response.tenant
      return true
    } catch (error) {
      // Token is invalid, clear it
      user.value = null
      tenant.value = null
      token.value = null
      localStorage.removeItem('auth_token')
      return false
    }
  }

  async function loadTenantInfo() {
    if (!user.value || user.value.role !== 'tenant_user') return

    try {
      const response = await api.me()
      tenant.value = response.tenant
    } catch (error) {
      console.error('Failed to load tenant info:', error)
    }
  }

  return {
    // State
    user,
    tenant,
    token,
    loading,

    // Getters
    isAuthenticated,
    isTenantUser,

    // Actions
    login,
    logout,
    checkAuth,
    loadTenantInfo,
  }
})
