import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi } from '../lib/api'
import { auth0Service } from '../lib/auth0'
import type { User } from '../types'

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const token = ref<string | null>(localStorage.getItem('auth_token'))
  const loading = ref(false)
  const error = ref<string | null>(null)

  const isAuthenticated = computed(() => !!user.value && !!token.value)
  const hasTenant = computed(() => !!user.value?.tenant || !!user.value?.tenant_id)

  async function loadUser() {
    if (!token.value) return

    try {
      loading.value = true
      error.value = null
      user.value = await authApi.getMe()
    } catch (err: any) {
      error.value = err.response?.data?.error || 'Failed to load user'
      // Clear invalid token
      if (err.response?.status === 401) {
        logout()
      }
    } finally {
      loading.value = false
    }
  }

  function setAuth(userData: User, authToken: string) {
    user.value = userData
    token.value = authToken
    localStorage.setItem('auth_token', authToken)
  }

  function logout() {
    user.value = null
    token.value = null
    localStorage.removeItem('auth_token')
  }

  function clearError() {
    error.value = null
  }

  async function login() {
    try {
      loading.value = true
      error.value = null
      await auth0Service.initialize()
      await auth0Service.login()
    } catch (err: any) {
      error.value = err.message || 'Login failed'
    } finally {
      loading.value = false
    }
  }

  async function auth0Logout() {
    try {
      loading.value = true
      error.value = null
      await auth0Service.logout()
      logout() // Clear local state
    } catch (err: any) {
      error.value = err.message || 'Logout failed'
    } finally {
      loading.value = false
    }
  }

  async function handleAuthCallback() {
    try {
      loading.value = true
      error.value = null

      await auth0Service.initialize()
      await auth0Service.handleRedirectCallback()

      // Get token and user from Auth0
      const auth0Token = await auth0Service.getToken()
      const auth0User = await auth0Service.getUser()

      if (!auth0Token) {
        throw new Error('No token received from Auth0')
      }

      if (!auth0User) {
        throw new Error('No user info received from Auth0')
      }

      // Exchange Auth0 token and user info for our JWT
      const response = await authApi.loginWithAuth0(auth0Token, auth0User)
      // Set the token first
      token.value = response.token
      localStorage.setItem('auth_token', response.token)

      // Now fetch complete user data with tenant information
      await checkAuth()

      return response
    } catch (err: any) {
      error.value = err.response?.data?.error || err.message || 'Authentication failed'
      throw err
    } finally {
      loading.value = false
    }
  }

  async function checkAuth() {
    if (!token.value) return false

    try {
      const response = await authApi.getMe()
      console.log('Auth API response:', response)

      // Handle both response formats
      if (response.user && response.tenant !== undefined) {
        // Expected format: { user: {...}, tenant: {...} }
        user.value = {
          ...response.user,
          tenant: response.tenant,
        }
      } else {
        // Direct user object format
        user.value = response
      }

      console.log('User after setting:', user.value)
      console.log('Has tenant:', !!user.value?.tenant)
      return true
    } catch (error) {
      console.error('Auth check error:', error)
      // Token is invalid, clear it
      user.value = null
      token.value = null
      localStorage.removeItem('auth_token')
      return false
    }
  }

  return {
    user,
    token,
    loading,
    error,
    isAuthenticated,
    hasTenant,
    loadUser,
    setAuth,
    logout,
    clearError,
    login,
    auth0Logout,
    handleAuthCallback,
    checkAuth,
  }
})
