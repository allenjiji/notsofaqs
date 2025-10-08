import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { api } from '@/lib/api'
import { auth0Service } from '@/lib/auth0'
import type { User } from '@/types'

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const token = ref<string | null>(localStorage.getItem('auth_token'))
  const loading = ref(false)

  const isAuthenticated = computed(() => !!user.value && !!token.value)

  async function login() {
    loading.value = true
    try {
      await auth0Service.login()
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function handleAuthCallback() {
    loading.value = true
    try {
      await auth0Service.handleRedirectCallback()

      const auth0Token = await auth0Service.getToken()
      if (!auth0Token) {
        throw new Error('No token received from Auth0')
      }

      // Get user info from Auth0
      const auth0User = await auth0Service.getUser()
      if (!auth0User) {
        throw new Error('No user info received from Auth0')
      }

      // Exchange Auth0 token and user info for our JWT
      const response = await api.loginWithAuth0(auth0Token, auth0User)
      user.value = response.user
      token.value = response.token
      localStorage.setItem('auth_token', response.token)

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
      await auth0Service.logout()
    } catch (error) {
      console.error('Logout error:', error)
    } finally {
      user.value = null
      token.value = null
      localStorage.removeItem('auth_token')
    }
  }

  async function checkAuth() {
    if (!token.value) return false

    try {
      const response = await api.me()
      user.value = response.user
      return true
    } catch (error) {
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
    isAuthenticated,
    login,
    handleAuthCallback,
    logout,
    checkAuth
  }
})
