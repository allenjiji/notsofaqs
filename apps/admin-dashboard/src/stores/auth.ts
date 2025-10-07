import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { api } from '@/lib/api'
import type { User } from '@/types'

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const token = ref<string | null>(localStorage.getItem('auth_token'))
  const loading = ref(false)

  const isAuthenticated = computed(() => !!user.value && !!token.value)

  async function login(email: string, password: string) {
    loading.value = true
    try {
      const response = await api.login(email, password)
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

  async function register(userData: any) {
    loading.value = true
    try {
      const response = await api.register(userData)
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
    register,
    logout,
    checkAuth
  }
})
