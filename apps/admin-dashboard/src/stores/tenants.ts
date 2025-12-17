import { defineStore } from 'pinia'
import { ref } from 'vue'
import { api } from '@/lib/api'
import type { Tenant, PaginatedResponse } from '@/types'

export const useTenantsStore = defineStore('tenants', () => {
  const tenants = ref<Tenant[]>([])
  const currentTenant = ref<Tenant | null>(null)
  const loading = ref(false)
  const pagination = ref({
    current_page: 1,
    total_pages: 1,
    total_count: 0,
    per_page: 10,
  })

  async function fetchTenants(page = 1, perPage = 10) {
    loading.value = true
    try {
      const response: PaginatedResponse<Tenant> = await api.getTenants(page, perPage)
      tenants.value = response.data
      pagination.value = response.pagination
      return response
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function fetchTenant(id: number) {
    loading.value = true
    try {
      const tenant = await api.getTenant(id)
      currentTenant.value = tenant
      return tenant
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function createTenant(tenantData: Partial<Tenant>) {
    loading.value = true
    try {
      const tenant = await api.createTenant(tenantData)
      tenants.value.unshift(tenant)
      return tenant
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function updateTenant(id: number, tenantData: Partial<Tenant>) {
    loading.value = true
    try {
      const tenant = await api.updateTenant(id, tenantData)

      // Update in tenants list
      const index = tenants.value.findIndex(t => t.id === id)
      if (index !== -1) {
        tenants.value[index] = tenant
      }

      // Update current tenant if it's the same
      if (currentTenant.value?.id === id) {
        currentTenant.value = tenant
      }

      return tenant
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function deleteTenant(id: number) {
    loading.value = true
    try {
      await api.deleteTenant(id)
      tenants.value = tenants.value.filter(t => t.id !== id)

      if (currentTenant.value?.id === id) {
        currentTenant.value = null
      }
    } catch (error) {
      throw error
    } finally {
      loading.value = false
    }
  }

  async function validateSlug(slug: string) {
    try {
      const response = await api.validateTenantSlug(slug)
      return response.available
    } catch (error) {
      return false
    }
  }

  return {
    tenants,
    currentTenant,
    loading,
    pagination,
    fetchTenants,
    fetchTenant,
    createTenant,
    updateTenant,
    deleteTenant,
    validateSlug,
  }
})
