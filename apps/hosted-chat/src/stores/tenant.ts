import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import type { RuntimeConfig } from '@/lib/types'
import { createApiService } from '@/services/api'

export interface TenantInfo {
  id: string
  slug: string
  name: string
  plan: string
  status: string
  primary_color?: string
  logo_url?: string
  domain_whitelist?: string[]
}

export const useTenantStore = defineStore('tenant', () => {
  // State
  const tenant = ref<TenantInfo | null>(null)
  const loading = ref(false)
  const error = ref<string | null>(null)
  const isValid = ref(false)

  // Getters
  const hasTenant = computed(() => tenant.value !== null)
  const tenantName = computed(() => tenant.value?.name || 'Unknown Tenant')
  const tenantSlug = computed(() => tenant.value?.slug || '')
  const isActive = computed(() => tenant.value?.status === 'active')
  const canUseChat = computed(() => hasTenant.value && isActive.value && isValid.value)

  // Actions
  async function loadTenant(runtime: RuntimeConfig) {
    loading.value = true
    error.value = null
    isValid.value = false

    try {
      const apiService = createApiService(runtime)

      // First validate the tenant and API key combination
      const isValidTenant = await apiService.tenant.validateTenant(runtime.tenant, runtime.pubKey)

      if (!isValidTenant) {
        throw new Error('Invalid tenant or API key')
      }

      // Load tenant information
      const tenantInfo = await apiService.tenant.getTenantBySlug(runtime.tenant)
      tenant.value = tenantInfo
      isValid.value = true
    } catch (err) {
      error.value = err instanceof Error ? err.message : 'Failed to load tenant information'
      console.error('Tenant load error:', err)
      isValid.value = false
    } finally {
      loading.value = false
    }
  }

  async function validateTenant(runtime: RuntimeConfig): Promise<boolean> {
    try {
      const apiService = createApiService(runtime)
      const isValidTenant = await apiService.tenant.validateTenant(runtime.tenant, runtime.pubKey)
      isValid.value = isValidTenant
      return isValidTenant
    } catch (err) {
      console.error('Tenant validation error:', err)
      isValid.value = false
      return false
    }
  }

  function clearError() {
    error.value = null
  }

  function resetTenant() {
    tenant.value = null
    error.value = null
    isValid.value = false
  }

  return {
    // State
    tenant,
    loading,
    error,
    isValid,

    // Getters
    hasTenant,
    tenantName,
    tenantSlug,
    isActive,
    canUseChat,

    // Actions
    loadTenant,
    validateTenant,
    clearError,
    resetTenant,
  }
})
