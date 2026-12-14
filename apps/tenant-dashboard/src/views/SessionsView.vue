<template>
  <div class="p-6">
    <div class="mb-6">
      <h2 class="text-2xl font-bold text-gray-900">Chat Sessions</h2>
      <p class="text-gray-600 mt-1">View and analyze all chat sessions for your organization</p>
    </div>

    <div v-if="loading" class="flex items-center justify-center py-12">
      <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <span class="ml-2 text-gray-600">Loading sessions...</span>
    </div>

    <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-lg p-4">
      <div class="text-red-800">{{ error }}</div>
    </div>

    <div v-else-if="sessions.length === 0" class="text-center py-12">
      <div class="text-gray-500">
        <svg
          class="w-12 h-12 mx-auto mb-4 text-gray-400"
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
        <h3 class="text-lg font-medium text-gray-900 mb-2">No sessions found</h3>
        <p class="text-gray-600">No chat sessions have been recorded yet.</p>
      </div>
    </div>

    <div v-else class="grid grid-cols-1 lg:grid-cols-3 gap-6">
      <!-- Sessions List -->
      <div class="lg:col-span-1">
        <div class="bg-white rounded-lg border border-gray-200">
          <div class="p-4 border-b border-gray-200">
            <h3 class="text-lg font-medium text-gray-900">All Sessions</h3>
            <p class="text-sm text-gray-600">{{ sessions.length }} total sessions</p>
          </div>

          <div class="max-h-96 overflow-y-auto">
            <div
              v-for="session in sessions"
              :key="session.id"
              @click="selectSession(session)"
              class="p-4 border-b border-gray-100 cursor-pointer hover:bg-gray-50 transition-colors"
              :class="{ 'bg-blue-50 border-blue-200': selectedSession?.id === session.id }"
            >
              <div class="flex items-start justify-between">
                <div class="flex-1 min-w-0">
                  <div class="text-sm font-medium text-gray-900 truncate">
                    Session {{ session.id }}
                  </div>
                  <div class="text-xs text-gray-500 mt-1">
                    {{ formatDate(session.created_at) }}
                  </div>
                  <div class="text-xs text-gray-500">{{ session.message_count || 0 }} messages</div>
                </div>
                <div class="ml-2 flex-shrink-0">
                  <svg
                    class="w-4 h-4 text-gray-400"
                    fill="none"
                    stroke="currentColor"
                    viewBox="0 0 24 24"
                  >
                    <path
                      stroke-linecap="round"
                      stroke-linejoin="round"
                      stroke-width="2"
                      d="M9 5l7 7-7 7"
                    />
                  </svg>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Session Details -->
      <div class="lg:col-span-2">
        <div
          v-if="!selectedSession"
          class="bg-white rounded-lg border border-gray-200 p-8 text-center"
        >
          <svg
            class="w-12 h-12 mx-auto mb-4 text-gray-400"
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
          <h3 class="text-lg font-medium text-gray-900 mb-2">Select a session</h3>
          <p class="text-gray-600">Choose a session from the list to view the Q&A conversation.</p>
        </div>

        <div v-else class="bg-white rounded-lg border border-gray-200">
          <div class="p-4 border-b border-gray-200">
            <div class="flex items-center justify-between">
              <div>
                <h3 class="text-lg font-medium text-gray-900">Session {{ selectedSession.id }}</h3>
                <p class="text-sm text-gray-600">{{ formatDate(selectedSession.created_at) }}</p>
              </div>
              <div class="text-sm text-gray-500">
                {{ selectedSession.message_count || 0 }} messages
              </div>
            </div>
          </div>

          <div class="p-4 max-h-96 overflow-y-auto">
            <div v-if="sessionMessages.length === 0" class="text-center py-8 text-gray-500">
              No messages found for this session.
            </div>

            <div v-else class="space-y-6">
              <div v-for="qaPair in sessionMessages" :key="qaPair.id" class="qa-pair">
                <!-- Question -->
                <div class="question-section">
                  <h4 class="question-heading">{{ qaPair.question }}</h4>
                </div>

                <!-- Answer -->
                <div class="answer-section">
                  <div class="answer-content">
                    <div class="prose prose-slate max-w-none prose-sm" v-html="sanitizeHtmlWithLinks(qaPair.answer)"></div>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { api } from '@/lib/api'
import { sanitizeHtmlWithLinks } from '@/lib/sanitize'

interface Session {
  id: string
  created_at: string
  updated_at: string
  message_count?: number
}

interface QAPair {
  id: string
  question: string
  answer: string
}

const authStore = useAuthStore()
const sessions = ref<Session[]>([])
const selectedSession = ref<Session | null>(null)
const sessionMessages = ref<QAPair[]>([])
const loading = ref(true)
const error = ref('')

// Group messages into Q&A pairs
const groupMessagesIntoPairs = (messages: any[]): QAPair[] => {
  const pairs: QAPair[] = []

  for (let i = 0; i < messages.length; i += 2) {
    const question = messages[i]
    const answer = messages[i + 1]

    if (question && question.role === 'user' && answer && answer.role === 'assistant') {
      pairs.push({
        id: `${question.id}-${answer.id}`,
        question: question.content,
        answer: answer.content,
      })
    }
  }

  return pairs.reverse() // Show newest first
}

async function loadSessions() {
  try {
    loading.value = true
    error.value = ''

    const response = await api.getSessions()
    sessions.value = response.sessions || []
  } catch (err) {
    error.value = err instanceof Error ? err.message : 'Failed to load sessions'
    console.error('Sessions load error:', err)
  } finally {
    loading.value = false
  }
}

async function selectSession(session: Session) {
  selectedSession.value = session

  try {
    const response = await api.getSessionMessages(session.id)
    sessionMessages.value = groupMessagesIntoPairs(response.messages || [])
  } catch (err) {
    console.error('Session messages load error:', err)
    sessionMessages.value = []
  }
}

function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return (
    date.toLocaleDateString() +
    ' ' +
    date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  )
}

onMounted(() => {
  loadSessions()
})
</script>

<style scoped>
.qa-pair {
  @apply mb-6;
}

.question-section {
  @apply mb-3;
}

.question-heading {
  @apply text-lg font-bold text-gray-900 leading-tight;
}

.answer-section {
  @apply ml-0;
}

.answer-content {
  @apply text-gray-800 leading-relaxed;
}
</style>
