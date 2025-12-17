import { defineStore } from 'pinia'
import { ref } from 'vue'
import { analyticsApi } from '../lib/api'
import type { PlatformAnalytics, TenantAnalytics } from '../types'

export const useAnalyticsStore = defineStore('analytics', () => {
  const loading = ref(false)
  const error = ref<string | null>(null)
  const platformAnalytics = ref<PlatformAnalytics | null>(null)
  const tenantAnalytics = ref<Record<number, TenantAnalytics>>({})

  // Platform-wide analytics
  async function fetchPlatformAnalytics(dateRange?: { from_date?: string; to_date?: string }) {
    try {
      loading.value = true
      error.value = null
      const analytics = await analyticsApi.getPlatformAnalytics(dateRange)
      platformAnalytics.value = analytics
      return analytics
    } catch (err: any) {
      error.value = err.response?.data?.error || 'Failed to fetch platform analytics'
      throw err
    } finally {
      loading.value = false
    }
  }

  // Tenant-specific analytics
  async function fetchTenantAnalytics(
    tenantId: number,
    dateRange?: { from_date?: string; to_date?: string }
  ) {
    try {
      loading.value = true
      error.value = null
      const analytics = await analyticsApi.getTenantAnalytics(tenantId, dateRange)
      tenantAnalytics.value[tenantId] = analytics
      return analytics
    } catch (err: any) {
      error.value = err.response?.data?.error || 'Failed to fetch tenant analytics'
      throw err
    } finally {
      loading.value = false
    }
  }

  // Get cached tenant analytics
  function getTenantAnalytics(tenantId: number): TenantAnalytics | null {
    return tenantAnalytics.value[tenantId] || null
  }

  // Clear error
  function clearError() {
    error.value = null
  }

  // Clear all analytics data
  function clearAnalytics() {
    platformAnalytics.value = null
    tenantAnalytics.value = {}
  }

  return {
    loading,
    error,
    platformAnalytics,
    tenantAnalytics,
    fetchPlatformAnalytics,
    fetchTenantAnalytics,
    getTenantAnalytics,
    clearError,
    clearAnalytics,
  }
})
