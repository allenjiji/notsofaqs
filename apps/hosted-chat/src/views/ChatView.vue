<template>
  <div class="min-h-screen gradient-bg">
    <!-- Loading state for tenant initialization -->
    <div v-if="tenantStore.loading" class="min-h-screen flex items-center justify-center">
      <div class="text-center">
        <div
          class="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto mb-4"
        ></div>
        <p class="text-gray-600">Loading tenant configuration...</p>
      </div>
    </div>

    <!-- Error state for tenant initialization -->
    <div v-else-if="tenantStore.error" class="min-h-screen flex items-center justify-center">
      <div class="text-center max-w-md mx-auto px-4">
        <div class="bg-red-50 border border-red-200 rounded-lg p-6">
          <div class="text-red-600 mb-2">
            <svg class="w-8 h-8 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M12 9v2m0 4h.01m-6.938 4h13.856c1.54 0 2.502-1.667 1.732-2.5L13.732 4c-.77-.833-1.964-.833-2.732 0L3.732 16.5c-.77.833.192 2.5 1.732 2.5z"
              />
            </svg>
          </div>
          <h3 class="text-lg font-medium text-red-800 mb-2">Configuration Error</h3>
          <p class="text-red-700 mb-4">{{ tenantStore.error }}</p>
          <button
            @click="retryInitialization"
            class="bg-red-600 text-white px-4 py-2 rounded-lg hover:bg-red-700 transition-colors"
          >
            Retry
          </button>
        </div>
      </div>
    </div>

    <!-- Main app content -->
    <template v-else>
      <!-- Header -->
      <HeaderBar :tenant="tenantStore.tenantName" />

      <!-- Main content -->
      <main class="pb-8">
        <!-- Ask bar -->
        <AskBar
          v-model:question="chatStore.question"
          :loading="chatStore.loading"
          :error="chatStore.error"
          @submit="handleAsk"
          @dev-config-change="handleDevConfigChange"
        />

        <!-- Messages -->
        <div v-if="chatStore.loading" class="max-w-4xl mx-auto px-4 pb-6 space-y-8">
          <!-- Current question being asked with loading -->
          <div class="qa-pair">
            <!-- Question -->
            <div class="question-section">
              <h2 class="question-heading">{{ currentQuestion }}</h2>
            </div>

            <!-- Answer with shimmer loading -->
            <div class="answer-section">
              <div class="answer-content shimmer-loading">
                <div class="shimmer-line"></div>
                <div class="shimmer-line"></div>
                <div class="shimmer-line short"></div>
              </div>
            </div>
          </div>

          <!-- Previous Q&A pairs -->
          <div v-for="qaPair in qaPairs" :key="qaPair.id" class="qa-pair">
            <!-- Question -->
            <div class="question-section">
              <h2 class="question-heading">{{ qaPair.question }}</h2>
            </div>

            <!-- Answer -->
            <div class="answer-section">
              <div class="answer-content">
                <div class="prose prose-slate max-w-none" v-html="sanitizeHtmlWithLinks(qaPair.answer)"></div>
              </div>

              <!-- Where the answer came from. Absent when the pipeline had no
                   supporting evidence, which is itself the signal. -->
              <div v-if="qaPair.sources.length" class="sources-section">
                <p class="sources-label">Sources</p>
                <div class="sources-list">
                  <SourceChip
                    v-for="citation in qaPair.sources"
                    :key="citation.n"
                    :citation="citation"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>

        <div v-else-if="chatStore.hasMessages" class="max-w-4xl mx-auto px-4 pb-6 space-y-8">
          <div v-for="qaPair in qaPairs" :key="qaPair.id" class="qa-pair">
            <!-- Question -->
            <div class="question-section">
              <h2 class="question-heading">{{ qaPair.question }}</h2>
            </div>

            <!-- Answer -->
            <div class="answer-section">
              <div class="answer-content">
                <div class="prose prose-slate max-w-none" v-html="sanitizeHtmlWithLinks(qaPair.answer)"></div>
              </div>

              <!-- Where the answer came from. Absent when the pipeline had no
                   supporting evidence, which is itself the signal. -->
              <div v-if="qaPair.sources.length" class="sources-section">
                <p class="sources-label">Sources</p>
                <div class="sources-list">
                  <SourceChip
                    v-for="citation in qaPair.sources"
                    :key="citation.n"
                    :citation="citation"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Empty state -->
        <EmptyState v-else @ask-sample="handleSampleQuestion" />
      </main>
    </template>

    <!-- Theme toggle (dev only) -->
    <div v-if="showThemeToggle" class="fixed top-4 right-4 z-50">
      <div class="bg-white/90 backdrop-blur-sm rounded-lg shadow-lg p-3 border border-white/20">
        <h3 class="text-sm font-medium mb-2">Theme</h3>
        <div class="grid grid-cols-2 gap-2">
          <button
            v-for="(theme, name) in themePresets"
            :key="name"
            @click="applyTheme(theme)"
            class="w-8 h-8 rounded border-2 border-gray-200 hover:border-gray-400 transition-colors"
            :style="{ backgroundColor: theme.primary }"
            :title="name"
          ></button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, computed, watch } from 'vue'
import { sanitizeHtmlWithLinks } from '@/lib/sanitize'
import SourceChip from '@/components/SourceChip.vue'
import type { Citation } from '@/lib/types'
import { useChatStore } from '@/stores/chat'
import { useWidgetStore } from '@/stores/widget'
import { useTenantStore } from '@/stores/tenant'
import { getRuntimeConfig, getInitialQuestion, isDevThemeMode } from '@/lib/config'
import { applyTheme, getThemePresets } from '@/lib/theme'
import type { RuntimeConfig } from '@/lib/types'

// Components
import HeaderBar from '@/components/HeaderBar.vue'
import AskBar from '@/components/AskBar.vue'
import AnswerCard from '@/components/AnswerCard.vue'
import EmptyState from '@/components/EmptyState.vue'
import LoadingSkeleton from '@/components/LoadingSkeleton.vue'

interface Props {
  tenant?: string
}

const _props = withDefaults(defineProps<Props>(), {
  tenant: 'demo',
})

// Stores
const chatStore = useChatStore()
const widgetStore = useWidgetStore()
const tenantStore = useTenantStore()

// Track the current question being asked
const currentQuestion = ref('')

// Configuration
const runtimeConfig = ref<RuntimeConfig>(getRuntimeConfig())
const showThemeToggle = computed(() => isDevThemeMode())
const themePresets = getThemePresets()

// Group messages into Q&A pairs
const qaPairs = computed(() => {
  const pairs: Array<{
    id: string
    question: string
    answer: string
    sources: Citation[]
  }> = []

  const messages = chatStore.messages

  // Process messages in order, looking for user-assistant pairs
  let i = 0
  while (i < messages.length) {
    const message = messages[i]

    if (message.role === 'user') {
      // Look for the next assistant message
      const nextMessage = messages[i + 1]
      if (nextMessage && nextMessage.role === 'assistant') {
        pairs.push({
          id: `${message.id}-${nextMessage.id}`,
          question: message.content,
          answer: nextMessage.content,
          // Citations are the point of the product, so they travel with the
          // answer rather than being dropped during pairing.
          sources: (nextMessage.citations as Citation[]) ?? [],
        })
        i += 2 // Skip both user and assistant messages
      } else {
        // User message without assistant response (shouldn't happen in normal flow)
        i += 1
      }
    } else {
      // Skip any orphaned assistant messages
      i += 1
    }
  }

  // Reverse the array so newest questions appear at the top
  return pairs.reverse()
})

// Handle ask submission
async function handleAsk(question: string) {
  if (!tenantStore.canUseChat) {
    console.error('Cannot use chat: tenant not validated')
    return
  }

  // Store the current question being asked
  currentQuestion.value = question

  await chatStore.askQuestion(runtimeConfig.value, question)
}

// Handle sample question
async function handleSampleQuestion(question: string) {
  chatStore.setQuestion(question)
  await handleAsk(question)
}

// Handle dev config changes
function handleDevConfigChange(config: RuntimeConfig) {
  runtimeConfig.value = config
  // Re-initialize stores with new config
  initializeStores()
}

// Retry initialization
async function retryInitialization() {
  tenantStore.clearError()
  await initializeStores()
}

// Initialize all stores
async function initializeStores() {
  try {
    // Load tenant information first
    await tenantStore.loadTenant(runtimeConfig.value)

    // If tenant is valid, load widget configuration
    if (tenantStore.isValid) {
      await widgetStore.loadConfig(runtimeConfig.value)
    }
  } catch (error) {
    console.error('Failed to initialize stores:', error)
  }
}

// Watch for runtime config changes
watch(
  runtimeConfig,
  () => {
    initializeStores()
  },
  { deep: true }
)

// Initialize app
onMounted(async () => {
  // Initialize theme
  applyTheme()

  // Initialize stores
  await initializeStores()

  // Initialize chat session and load conversation history
  if (tenantStore.canUseChat) {
    chatStore.initializeSession()
    await chatStore.loadConversation(runtimeConfig.value)
  }

  // Prefill question from URL
  const initialQuestion = getInitialQuestion()
  if (initialQuestion && tenantStore.canUseChat) {
    chatStore.prefillFromURL(initialQuestion)
    // Auto-ask if question is provided in URL
    await chatStore.askQuestion(runtimeConfig.value, initialQuestion)
  }
})
</script>

<style scoped>
.qa-pair {
  @apply mb-12;
}

.question-section {
  @apply mb-6;
}

.question-heading {
  @apply text-2xl font-bold text-gray-900 leading-tight;
}

.answer-section {
  @apply ml-0;
}

.answer-content {
  @apply text-gray-800 leading-relaxed;
}

/* Shimmer loading styles */
.shimmer-loading {
  @apply space-y-3;
}

.shimmer-line {
  @apply h-4 bg-gray-200 rounded animate-pulse;
  width: 100%;
}

.shimmer-line.short {
  width: 60%;
}

/* Smooth scroll behavior for new Q&A pairs */
.qa-pair {
  animation: slideInUp 0.3s ease-out;
}

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.sources-section {
  margin-top: 1rem;
  padding-top: 0.75rem;
  border-top: 1px solid rgb(229 231 235);
}

.sources-label {
  font-size: 0.6875rem;
  font-weight: 600;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: rgb(107 114 128);
  margin-bottom: 0.5rem;
}

.sources-list {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}
</style>
