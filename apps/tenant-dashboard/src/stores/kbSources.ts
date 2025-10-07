import { defineStore } from 'pinia'
import { ref } from 'vue'
import { api } from '@/lib/api'
import type { KBSource } from '@/types'

export const useKBSourcesStore = defineStore('kbSources', () => {
  // State
  const kbSources = ref<KBSource[]>([])
  const loading = ref(false)

  // Actions
  async function fetchKBSources() {
    loading.value = true
    try {
      const response = await api.getKBSources()
      kbSources.value = response.kb_sources
      return response.kb_sources
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function createKBSource(kbSource: Partial<KBSource>) {
    try {
      const response = await api.createKBSource(kbSource)
      kbSources.value.push(response.kb_source)
      return response.kb_source
    } catch (error) {
      throw error
    }
  }

  async function deleteKBSource(id: number) {
    try {
      await api.deleteKBSource(id)
      kbSources.value = kbSources.value.filter(kb => kb.id !== id)
    } catch (error) {
      throw error
    }
  }

  async function ingestKBSource(id: number) {
    try {
      await api.ingestKBSource(id)
      // Update the status of the KB source
      const kbSource = kbSources.value.find(kb => kb.id === id)
      if (kbSource) {
        kbSource.status = 'processing'
      }
    } catch (error) {
      throw error
    }
  }

  return {
    // State
    kbSources,
    loading,

    // Actions
    fetchKBSources,
    createKBSource,
    deleteKBSource,
    ingestKBSource,
  }
})
