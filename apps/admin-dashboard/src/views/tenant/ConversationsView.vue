<template>
  <div>
    <div class="mb-8">
      <h2 class="text-xl font-bold text-gray-900">Conversations</h2>
      <p class="mt-2 text-sm text-gray-600">View and manage conversations for {{ tenant.name }}.</p>
    </div>

    <Card class="p-6">
      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading conversations...</p>
      </div>

      <div v-else-if="conversations.length === 0" class="text-center py-8">
        <p class="text-gray-500">No conversations found yet.</p>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="conversation in conversations"
          :key="conversation.id"
          class="flex items-center justify-between p-4 border rounded-lg hover:bg-gray-50 cursor-pointer"
        >
          <div class="flex items-center">
            <div class="h-10 w-10 rounded-full bg-gray-300 flex items-center justify-center">
              <svg
                class="h-5 w-5 text-gray-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"
                />
              </svg>
            </div>
            <div class="ml-4">
              <p class="text-sm font-medium text-gray-900">
                {{ conversation.messages_count }} messages
              </p>
              <p class="text-sm text-gray-500">{{ formatDate(conversation.created_at) }}</p>
            </div>
          </div>
          <div class="text-right">
            <p class="text-sm text-gray-900">{{ conversation.source }}</p>
            <p class="text-sm text-gray-500">{{ conversation.user_session_id.slice(0, 8) }}...</p>
          </div>
        </div>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import Card from '@/components/ui/Card.vue'
import { formatDate } from '@/lib/utils'
import type { Tenant, Conversation } from '@/types'

interface Props {
  tenant: Tenant
}

const props = defineProps<Props>()

const conversations = ref<Conversation[]>([])
const loading = ref(false)

onMounted(async () => {
  await loadConversations()
})

async function loadConversations() {
  loading.value = true
  try {
    // TODO: Implement API call
    conversations.value = []
  } catch (error) {
    console.error('Error loading conversations:', error)
  } finally {
    loading.value = false
  }
}
</script>
