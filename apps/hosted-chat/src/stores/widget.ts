import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { WidgetConfig, RuntimeConfig } from '@/lib/types'
import { createApiService } from '@/services/api'

export const useWidgetStore = defineStore('widget', () => {
  // State
  const config = ref<WidgetConfig | null>(null)
  const loading = ref(false)
  const error = ref<string | null>(null)

  // Getters
  const hasConfig = computed(() => config.value !== null)
  const primaryColor = computed(() => config.value?.primary_color || '#3b82f6')
  const bubbleText = computed(() => config.value?.bubble_text || 'Ask AI')
  const position = computed(() => config.value?.position || 'right')
  const logoUrl = computed(() => config.value?.logo_url)

  // Actions
  async function loadConfig(runtime: RuntimeConfig) {
    loading.value = true
    error.value = null

    try {
      const apiService = createApiService(runtime)
      const widgetConfig = await apiService.widgetConfig.getConfig(runtime.tenant)
      config.value = widgetConfig
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Failed to load widget configuration'
      console.error('Widget config error:', err)

      // Set default config on error
      config.value = {
        bubble_text: 'Ask AI',
        position: 'right',
        primary_color: '#3b82f6',
      }
    } finally {
      loading.value = false
    }
  }

  async function updateConfig(runtime: RuntimeConfig, newConfig: Partial<WidgetConfig>) {
    if (!config.value) return

    loading.value = true
    error.value = null

    try {
      const apiService = createApiService(runtime)
      const updatedConfig = await apiService.widgetConfig.updateConfig(runtime.tenant, newConfig)
      config.value = updatedConfig
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Failed to update widget configuration'
      console.error('Widget config update error:', err)
    } finally {
      loading.value = false
    }
  }

  function clearError() {
    error.value = null
  }

  function resetConfig() {
    config.value = null
    error.value = null
  }

  return {
    // State
    config,
    loading,
    error,

    // Getters
    hasConfig,
    primaryColor,
    bubbleText,
    position,
    logoUrl,

    // Actions
    loadConfig,
    updateConfig,
    clearError,
    resetConfig,
  }
})
