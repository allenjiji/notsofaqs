<template>
  <div class="px-4 py-6 sm:px-0">
    <!-- Welcome message -->
    <div class="mb-8">
      <h1 class="text-2xl font-bold text-gray-900">
        Welcome back, {{ authStore.user?.first_name }}!
      </h1>
      <p class="mt-1 text-sm text-gray-600">
        Here's what's happening with your knowledge base and widget.
      </p>
    </div>

    <!-- Stats grid -->
    <div v-if="dashboardStore.stats" class="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4 mb-8">
      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <svg class="h-6 w-6 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
              </svg>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">
                  Knowledge Base Sources
                </dt>
                <dd class="text-lg font-medium text-gray-900">
                  {{ dashboardStore.stats.kb_sources_count }}
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>

      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <svg class="h-6 w-6 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z" />
              </svg>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">
                  Total Conversations
                </dt>
                <dd class="text-lg font-medium text-gray-900">
                  {{ dashboardStore.stats.conversations_count }}
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>

      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <svg class="h-6 w-6 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 8h10M7 12h4m1 8l-4-4H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-3l-4 4z" />
              </svg>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">
                  Total Messages
                </dt>
                <dd class="text-lg font-medium text-gray-900">
                  {{ dashboardStore.stats.messages_count }}
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>

      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <svg class="h-6 w-6 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 7a2 2 0 012 2m4 0a6 6 0 01-7.743 5.743L11 17H9v2H7v2H4a1 1 0 01-1-1v-2.586a1 1 0 01.293-.707l5.964-5.964A6 6 0 1121 9z" />
              </svg>
            </div>
            <div class="ml-5 w-0 flex-1">
              <dl>
                <dt class="text-sm font-medium text-gray-500 truncate">
                  Active API Keys
                </dt>
                <dd class="text-lg font-medium text-gray-900">
                  {{ dashboardStore.stats.api_keys_count }}
                </dd>
              </dl>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- Quick actions -->
    <div class="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3 mb-8">
      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <h3 class="text-lg font-medium text-gray-900 mb-3">Quick Actions</h3>
          <div class="space-y-3">
            <router-link
              to="/kb-sources"
              class="block w-full text-left px-4 py-2 text-sm font-medium text-blue-600 hover:text-blue-500 hover:bg-blue-50 rounded-md"
            >
              Add Knowledge Base Source
            </router-link>
            <router-link
              to="/widget-config"
              class="block w-full text-left px-4 py-2 text-sm font-medium text-blue-600 hover:text-blue-500 hover:bg-blue-50 rounded-md"
            >
              Configure Widget
            </router-link>
            <router-link
              to="/onboarding"
              class="block w-full text-left px-4 py-2 text-sm font-medium text-blue-600 hover:text-blue-500 hover:bg-blue-50 rounded-md"
            >
              View Installation Guide
            </router-link>
            <a
              :href="hostedChatUrl"
              target="_blank"
              class="block w-full text-left px-4 py-2 text-sm font-medium text-green-600 hover:text-green-500 hover:bg-green-50 rounded-md"
            >
              Open Hosted Chat
            </a>
          </div>
        </div>
      </div>

      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <h3 class="text-lg font-medium text-gray-900 mb-3">Widget Preview</h3>
          <div class="text-sm text-gray-600">
            <p class="mb-2">Your widget is configured and ready to use.</p>
            <p class="text-xs text-gray-500">
              Primary Color: {{ dashboardStore.widgetConfig?.primary_color || 'Default' }}
            </p>
            <p class="text-xs text-gray-500">
              Button Text: {{ dashboardStore.widgetConfig?.button_text || 'Ask AI' }}
            </p>
          </div>
        </div>
      </div>

      <!-- Hosted Chat Section -->
      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <h3 class="text-lg font-medium text-gray-900 mb-3">Hosted Chat</h3>
          <div class="text-sm text-gray-600">
            <p class="mb-3">Your hosted chat is available at:</p>
            <div class="bg-gray-50 rounded-lg p-3 mb-3">
              <code class="text-sm text-blue-600 break-all">{{ hostedChatUrl }}</code>
            </div>
            <div class="flex gap-2">
              <button
                @click="openHostedChat"
                class="inline-flex items-center px-3 py-2 border border-transparent text-sm leading-4 font-medium rounded-md text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 6H6a2 2 0 00-2 2v10a2 2 0 002 2h10a2 2 0 002-2v-4M14 4h6m0 0v6m0-6L10 14"></path>
                </svg>
                Open Chat
              </button>
              <button
                @click="copyHostedChatUrl"
                class="inline-flex items-center px-3 py-2 border border-gray-300 text-sm leading-4 font-medium rounded-md text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                <svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z"></path>
                </svg>
                Copy URL
              </button>
            </div>
          </div>
        </div>
      </div>

      <div class="bg-white overflow-hidden shadow rounded-lg">
        <div class="p-5">
          <h3 class="text-lg font-medium text-gray-900 mb-3">Recent Activity</h3>
          <div v-if="dashboardStore.recentConversations.length > 0" class="space-y-2">
            <div
              v-for="conversation in dashboardStore.recentConversations.slice(0, 3)"
              :key="conversation.id"
              class="text-sm text-gray-600"
            >
              <p class="truncate">{{ conversation.messages?.[0]?.content || 'New conversation' }}</p>
              <p class="text-xs text-gray-400">{{ formatDate(conversation.created_at) }}</p>
            </div>
          </div>
          <div v-else class="text-sm text-gray-500">
            No recent conversations yet.
          </div>
        </div>
      </div>
    </div>

    <!-- Loading state -->
    <div v-if="dashboardStore.loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading dashboard...</p>
    </div>

    <!-- Error state -->
    <div v-if="error" class="text-center py-8">
      <div class="bg-red-50 border border-red-200 rounded-md p-4">
        <div class="flex">
          <div class="flex-shrink-0">
            <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-sm font-medium text-red-800">Error loading dashboard</h3>
            <div class="mt-2 text-sm text-red-700">
              <p>{{ error }}</p>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- No data state -->
    <div v-if="!dashboardStore.loading && !dashboardStore.stats && !error" class="text-center py-8">
      <div class="bg-yellow-50 border border-yellow-200 rounded-md p-4">
        <div class="flex">
          <div class="flex-shrink-0">
            <svg class="h-5 w-5 text-yellow-400" viewBox="0 0 20 20" fill="currentColor">
              <path fill-rule="evenodd" d="M8.257 3.099c.765-1.36 2.722-1.36 3.486 0l5.58 9.92c.75 1.334-.213 2.98-1.742 2.98H4.42c-1.53 0-2.493-1.646-1.743-2.98l5.58-9.92zM11 13a1 1 0 11-2 0 1 1 0 012 0zm-1-8a1 1 0 00-1 1v3a1 1 0 002 0V6a1 1 0 00-1-1z" clip-rule="evenodd" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-sm font-medium text-yellow-800">No dashboard data</h3>
            <div class="mt-2 text-sm text-yellow-700">
              <p>Unable to load dashboard data. Please check your authentication and try again.</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, computed, ref } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { useDashboardStore } from '@/stores/dashboard'

const authStore = useAuthStore()
const dashboardStore = useDashboardStore()
const error = ref('')

const hostedChatUrl = computed(() => {
  if (!authStore.tenant?.slug) return '#'

  const hostname = window.location.hostname
  // For development, use localhost with /ask path
  if (hostname === 'localhost' || hostname.includes('.localhost')) {
    return `http://${authStore.tenant.slug}.localhost:3000/ask`
  }

  // For production, use the actual domain
  return `https://${authStore.tenant.slug}.getaskaway.com/ask`
})

function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return date.toLocaleDateString() + ' ' + date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
}

function openHostedChat() {
  window.open(hostedChatUrl.value, '_blank')
}

function copyHostedChatUrl() {
  navigator.clipboard.writeText(hostedChatUrl.value).then(() => {
    // You could add a toast notification here
  }).catch(err => {
    console.error('Failed to copy URL:', err)
  })
}

onMounted(async () => {
  try {
    await dashboardStore.loadDashboard()
  } catch (err: any) {
    error.value = err.message || 'Failed to load dashboard data'
    console.error('Dashboard load error:', err)
  }
})
</script>
