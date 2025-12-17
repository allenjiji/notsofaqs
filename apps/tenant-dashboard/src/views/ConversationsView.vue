<template>
  <div class="p-6">
    <div class="mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Conversations</h1>
      <p class="mt-1 text-sm text-gray-600">
        View and manage all user conversations with your knowledge base.
      </p>
    </div>

    <!-- Conversations List -->
    <div class="bg-white shadow rounded-lg">
      <div class="px-6 py-4 border-b border-gray-200">
        <h3 class="text-lg font-medium text-gray-900">All Conversations</h3>
      </div>

      <div v-if="conversations.length > 0" class="divide-y divide-gray-200">
        <div
          v-for="conversation in conversations"
          :key="conversation.id"
          class="px-6 py-4 hover:bg-gray-50"
        >
          <div class="flex items-center justify-between">
            <div class="flex-1 min-w-0">
              <p class="text-sm text-gray-900 truncate">
                {{ conversation.messages?.[0]?.content || 'New conversation' }}
              </p>
              <p class="text-xs text-gray-500 mt-1">
                {{ formatDate(conversation.created_at) }}
              </p>
            </div>
            <div class="ml-4 flex-shrink-0">
              <span
                class="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800"
              >
                {{ conversation.messages?.length || 0 }} messages
              </span>
            </div>
          </div>
        </div>
      </div>

      <div v-else class="text-center py-8">
        <svg
          class="mx-auto h-12 w-12 text-gray-400"
          fill="none"
          viewBox="0 0 24 24"
          stroke="currentColor"
        >
          <path
            stroke-linecap="round"
            stroke-linejoin="round"
            stroke-width="2"
            d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"
          />
        </svg>
        <h3 class="mt-2 text-sm font-medium text-gray-900">No conversations yet</h3>
        <p class="mt-1 text-sm text-gray-500">
          Conversations will appear here once users start asking questions.
        </p>
      </div>
    </div>

    <!-- Loading state -->
    <div v-if="loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading conversations...</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useDashboardStore } from '@/stores/dashboard'

interface Conversation {
  id: string
  created_at: string
  messages?: Array<{
    content: string
  }>
}

const dashboardStore = useDashboardStore()
const conversations = ref<Conversation[]>([])
const loading = ref(false)

function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return (
    date.toLocaleDateString() +
    ' ' +
    date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  )
}

onMounted(async () => {
  loading.value = true
  try {
    await dashboardStore.loadDashboard()
    conversations.value = (dashboardStore.recentConversations as Conversation[]) || []
  } catch (error) {
    console.error('Failed to load conversations:', error)
  } finally {
    loading.value = false
  }
})
</script>
