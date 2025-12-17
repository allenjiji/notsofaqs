import { defineStore } from 'pinia'
import { ref } from 'vue'
import { tenantApi } from '../lib/api'
import type { Tenant, TenantCreationForm } from '../types'

export const useTenantStore = defineStore('tenant', () => {
  const loading = ref(false)
  const error = ref<string | null>(null)
  const slugValidation = ref<{ slug: string; valid: boolean; message?: string } | null>(null)

  async function createTenant(form: TenantCreationForm): Promise<Tenant | null> {
    try {
      loading.value = true
      error.value = null
      const tenant = await tenantApi.createTenant(form)
      return tenant
    } catch (err: any) {
      error.value = err.response?.data?.error || 'Failed to create tenant'
      return null
    } finally {
      loading.value = false
    }
  }

  async function validateSlug(slug: string): Promise<boolean> {
    try {
      const response = await tenantApi.validateSlug(slug)
      slugValidation.value = {
        slug,
        valid: response.valid,
        message: response.message || response.error,
      }
      return response.valid
    } catch (err: any) {
      slugValidation.value = {
        slug,
        valid: false,
        message: err.response?.data?.error || 'Failed to validate slug',
      }
      return false
    }
  }

  function clearError() {
    error.value = null
  }

  function clearSlugValidation() {
    slugValidation.value = null
  }

  return {
    loading,
    error,
    slugValidation,
    createTenant,
    validateSlug,
    clearError,
    clearSlugValidation,
  }
})
