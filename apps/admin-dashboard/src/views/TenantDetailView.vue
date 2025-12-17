<template>
  <div>
    <!-- Header -->
    <div class="mb-8">
      <div class="flex items-center justify-between">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">{{ tenant?.name || 'Loading...' }}</h1>
          <p class="mt-2 text-sm text-gray-600">{{ tenant?.slug }}.getaskaway.com</p>
        </div>
        <div class="flex items-center space-x-3">
          <span
            class="inline-flex px-2 py-1 text-xs font-semibold rounded-full"
            :class="
              tenant?.status === 'active'
                ? 'bg-green-100 text-green-800'
                : 'bg-gray-100 text-gray-800'
            "
          >
            {{ tenant?.status || 'active' }}
          </span>
          <Button variant="outline" @click="$router.push('/tenants')"> Back to Tenants </Button>
        </div>
      </div>
    </div>

    <!-- Navigation Tabs -->
    <div class="mb-6">
      <nav class="flex space-x-8">
        <router-link
          :to="`/tenants/${$route.params.id}`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantOverview'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          Overview
        </router-link>
        <router-link
          :to="`/tenants/${$route.params.id}/kb-sources`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantKBSources'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          KB Sources
        </router-link>
        <router-link
          :to="`/tenants/${$route.params.id}/conversations`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantConversations'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          Conversations
        </router-link>
        <router-link
          :to="`/tenants/${$route.params.id}/users`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantUsers'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          Users
        </router-link>
        <router-link
          :to="`/tenants/${$route.params.id}/analytics`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantAnalytics'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          Analytics
        </router-link>
        <router-link
          :to="`/tenants/${$route.params.id}/settings`"
          class="py-2 px-1 border-b-2 font-medium text-sm"
          :class="
            $route.name === 'TenantSettings'
              ? 'border-blue-500 text-blue-600'
              : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
          "
        >
          Settings
        </router-link>
      </nav>
    </div>

    <!-- Content -->
    <RouterView v-if="tenant" :tenant="tenant" />

    <!-- Loading State -->
    <div v-else-if="loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"></div>
      <p class="mt-2 text-sm text-gray-500">Loading tenant...</p>
    </div>

    <!-- Error State -->
    <div v-else class="text-center py-8">
      <p class="text-gray-500">Tenant not found</p>
      <Button @click="$router.push('/tenants')" class="mt-4"> Back to Tenants </Button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'
import { useRoute } from 'vue-router'
import { useTenantsStore } from '@/stores/tenants'
import Button from '@/components/ui/Button.vue'
import type { Tenant } from '@/types'

const route = useRoute()
const tenantsStore = useTenantsStore()

const tenant = ref<Tenant | null>(null)
const loading = ref(false)

onMounted(async () => {
  await loadTenant()
})

watch(
  () => route.params.id,
  async () => {
    await loadTenant()
  }
)

async function loadTenant() {
  const tenantId = parseInt(route.params.id as string)
  if (!tenantId) return

  loading.value = true
  try {
    tenant.value = await tenantsStore.fetchTenant(tenantId)
  } catch (error) {
    console.error('Error loading tenant:', error)
  } finally {
    loading.value = false
  }
}
</script>
