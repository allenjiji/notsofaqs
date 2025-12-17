<template>
  <div>
    <div class="mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Dashboard</h1>
      <p class="mt-2 text-sm text-gray-600">
        Welcome back, {{ authStore.user?.full_name }}! Here's what's happening with your tenants.
      </p>
    </div>

    <!-- Stats Grid -->
    <div class="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4 mb-8">
      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-blue-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M19 21V5a2 2 0 00-2-2H7a2 2 0 00-2 2v16m14 0h2m-2 0h-5m-9 0H3m2 0h5M9 7h1m-1 4h1m4-4h1m-1 4h1m-5 10v-5a1 1 0 011-1h2a1 1 0 011 1v5m-4 0h4"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">Total Tenants</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.totalTenants }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-green-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">Total Conversations</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.totalConversations }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-yellow-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">KB Sources</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.totalKBSources }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-purple-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M13 10V3L4 14h7v7l9-11h-7z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">Total Users</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.totalUsers }}</p>
          </div>
        </div>
      </Card>
    </div>

    <!-- Additional Platform Stats -->
    <div class="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3 mb-8">
      <Card class="p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-gray-500">Active Tenants</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.activeTenants }}</p>
          </div>
          <div class="h-8 w-8 rounded-md bg-green-100 flex items-center justify-center">
            <svg
              class="h-5 w-5 text-green-600"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"
              />
            </svg>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-gray-500">Total QNAs</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.totalMessages }}</p>
          </div>
          <div class="h-8 w-8 rounded-md bg-blue-100 flex items-center justify-center">
            <svg
              class="h-5 w-5 text-blue-600"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M7 8h10M7 12h4m1 8l-4-4H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-3l-4 4z"
              />
            </svg>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center justify-between">
          <div>
            <p class="text-sm font-medium text-gray-500">Recent Signups</p>
            <p class="text-2xl font-semibold text-gray-900">{{ stats.recentSignups }}</p>
          </div>
          <div class="h-8 w-8 rounded-md bg-purple-100 flex items-center justify-center">
            <svg
              class="h-5 w-5 text-purple-600"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M18 9v3m0 0v3m0-3h3m-3 0h-3m-2-5a4 4 0 11-8 0 4 4 0 018 0zM3 20a6 6 0 0112 0v1H3v-1z"
              />
            </svg>
          </div>
        </div>
      </Card>
    </div>

    <!-- Recent Tenants -->
    <Card class="p-6">
      <div class="flex items-center justify-between mb-4">
        <h2 class="text-lg font-medium text-gray-900">Recent Tenants</h2>
        <Button @click="$router.push('/tenants')" variant="outline" size="sm"> View All </Button>
      </div>

      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading tenants...</p>
      </div>

      <div v-else-if="recentTenants.length === 0" class="text-center py-8">
        <p class="text-gray-500">No tenants found. Create your first tenant to get started.</p>
        <Button @click="$router.push('/tenants')" class="mt-4"> Create Tenant </Button>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="tenant in recentTenants"
          :key="tenant.id"
          class="flex items-center justify-between p-4 border rounded-lg hover:bg-gray-50 cursor-pointer"
          @click="$router.push(`/tenants/${tenant.id}`)"
        >
          <div class="flex items-center">
            <div class="h-10 w-10 rounded-full bg-gray-300 flex items-center justify-center">
              <span class="text-sm font-medium text-gray-700">{{
                tenant.name.charAt(0).toUpperCase()
              }}</span>
            </div>
            <div class="ml-4">
              <p class="text-sm font-medium text-gray-900">{{ tenant.name }}</p>
              <p class="text-sm text-gray-500">{{ tenant.slug }}.getaskaway.com</p>
            </div>
          </div>
          <div class="text-right">
            <p class="text-sm text-gray-900">{{ tenant.conversations_count }} conversations</p>
            <p class="text-sm text-gray-500">{{ formatDate(tenant.created_at) }}</p>
          </div>
        </div>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { useTenantsStore } from '@/stores/tenants'
import { useAnalyticsStore } from '@/stores/analytics'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import { formatDate } from '@/lib/utils'
import type { Tenant } from '@/types'

const authStore = useAuthStore()
const tenantsStore = useTenantsStore()
const analyticsStore = useAnalyticsStore()

const loading = ref(false)
const stats = ref({
  totalTenants: 0,
  totalConversations: 0,
  totalKBSources: 0,
  totalUsers: 0,
  activeTenants: 0,
  totalMessages: 0,
  recentSignups: 0,
})

const recentTenants = ref<Tenant[]>([])

onMounted(async () => {
  await loadDashboardData()
})

async function loadDashboardData() {
  loading.value = true
  try {
    // Load platform analytics
    await analyticsStore.fetchPlatformAnalytics()
    const platformData = analyticsStore.platformAnalytics

    // Load recent tenants
    await tenantsStore.fetchTenants(1, 5)
    recentTenants.value = tenantsStore.tenants

    // Use platform analytics for stats
    if (platformData) {
      stats.value = {
        totalTenants: platformData.overview.total_tenants,
        totalConversations: platformData.overview.total_conversations,
        totalKBSources: platformData.overview.total_kb_sources,
        totalUsers: platformData.overview.total_users,
        activeTenants: platformData.overview.active_tenants || 0,
        totalMessages: platformData.overview.total_messages || 0,
        recentSignups: platformData.overview.recent_signups || 0,
      }
    } else {
      // Fallback to calculated stats
      stats.value = {
        totalTenants: tenantsStore.pagination.total_count,
        totalConversations: tenantsStore.tenants.reduce(
          (sum, tenant) => sum + tenant.conversations_count,
          0
        ),
        totalKBSources: tenantsStore.tenants.reduce(
          (sum, tenant) => sum + tenant.kb_sources_count,
          0
        ),
        totalUsers: 0,
        activeTenants: tenantsStore.tenants.filter(t => t.status === 'active').length,
        totalMessages: tenantsStore.tenants.reduce(
          (sum, tenant) => sum + (tenant.messages_count || 0),
          0
        ),
        recentSignups: tenantsStore.tenants.filter(t => {
          const createdDate = new Date(t.created_at)
          const weekAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000)
          return createdDate > weekAgo
        }).length,
      }
    }
  } catch (error) {
    console.error('Error loading dashboard data:', error)
  } finally {
    loading.value = false
  }
}
</script>
