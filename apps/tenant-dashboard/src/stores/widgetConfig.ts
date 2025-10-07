import { defineStore } from 'pinia'
import { ref } from 'vue'
import { api } from '@/lib/api'
import type { WidgetConfig } from '@/types'

export const useWidgetConfigStore = defineStore('widgetConfig', () => {
  // State
  const widgetConfig = ref<WidgetConfig | null>(null)
  const installationSnippets = ref<{
    modal: string
    inline: string
  } | null>(null)
  const publicKey = ref<string | null>(null)
  const loading = ref(false)

  // Actions
  async function fetchWidgetConfig() {
    loading.value = true
    try {
      const response = await api.getWidgetConfig()
      widgetConfig.value = response.widget_config
      return response.widget_config
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function updateWidgetConfig(config: Partial<WidgetConfig>) {
    try {
      const response = await api.updateWidgetConfig(config)
      widgetConfig.value = response.widget_config
      return response.widget_config
    } catch (error) {
      throw error
    }
  }

  async function fetchInstallationSnippets() {
    try {
      const response = await api.getWidgetInstallation()
      installationSnippets.value = response.installation_snippets
      publicKey.value = response.public_key
      return response
    } catch (error) {
      throw error
    }
  }

  return {
    // State
    widgetConfig,
    installationSnippets,
    publicKey,
    loading,

    // Actions
    fetchWidgetConfig,
    updateWidgetConfig,
    fetchInstallationSnippets,
  }
})
