import { defineStore } from 'pinia'
import { ref } from 'vue'
import { api } from '@/lib/api'
import type { DashboardStats, KBSource, WidgetConfig, Tenant } from '@/types'

export const useDashboardStore = defineStore('dashboard', () => {
  // State
  const stats = ref<DashboardStats | null>(null)
  const recentConversations = ref<any[]>([])
  const widgetConfig = ref<WidgetConfig | null>(null)
  const tenant = ref<Tenant | null>(null)
  const loading = ref(false)

  // Actions
  async function loadDashboard() {
    loading.value = true
    try {
      const response = await api.getDashboard()
      stats.value = response.stats
      recentConversations.value = response.recent_conversations
      widgetConfig.value = response.widget_config
      tenant.value = response.tenant
      return response
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function refreshStats() {
    if (stats.value) {
      await loadDashboard()
    }
  }

  return {
    // State
    stats,
    recentConversations,
    widgetConfig,
    tenant,
    loading,

    // Actions
    loadDashboard,
    refreshStats,
  }
})
