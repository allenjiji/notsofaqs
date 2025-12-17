<template>
  <div class="max-w-4xl mx-auto px-4 py-12">
    <form @submit.prevent="handleSubmit" class="space-y-6">
      <!-- Simple input with send button -->
      <div class="relative">
        <div class="flex items-center space-x-3">
          <!-- Main input field -->
          <input
            ref="inputRef"
            v-model="localQuestion"
            type="text"
            placeholder="Ask anything about the product"
            class="flex-1 input-primary"
            :disabled="loading"
            @keydown.enter.prevent="handleSubmit"
          />

          <!-- Send button -->
          <button
            type="submit"
            :disabled="!localQuestion.trim() || loading"
            class="w-12 h-12 flex items-center justify-center text-white rounded-xl transition-all disabled:opacity-50 disabled:cursor-not-allowed shadow-lg"
            :style="{ backgroundColor: 'var(--nfq-primary)' }"
            aria-label="Ask question"
          >
            <svg
              v-if="!loading"
              class="w-6 h-6"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"
              ></path>
            </svg>
            <div
              v-else
              class="w-6 h-6 border-2 border-white border-t-transparent rounded-full animate-spin"
            ></div>
          </button>
        </div>
      </div>

      <!-- Error message -->
      <div
        v-if="error"
        class="text-sm text-red-600 bg-red-50/90 backdrop-blur-sm px-4 py-3 rounded-xl border border-red-200"
      >
        {{ error }}
      </div>

      <!-- Dev controls -->
      <div
        v-if="showDevControls"
        class="space-y-3 p-4 bg-white/50 backdrop-blur-sm rounded-xl border border-white/20"
      >
        <h3 class="text-sm font-medium text-gray-700">Dev Controls</h3>
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div>
            <label class="block text-xs text-gray-600 mb-1">API Base</label>
            <input
              v-model="devConfig.apiBase"
              type="text"
              class="w-full px-2 py-1 text-sm border border-gray-300 rounded"
            />
          </div>
          <div>
            <label class="block text-xs text-gray-600 mb-1">Pub Key</label>
            <input
              v-model="devConfig.pubKey"
              type="text"
              class="w-full px-2 py-1 text-sm border border-gray-300 rounded"
            />
          </div>
          <div>
            <label class="block text-xs text-gray-600 mb-1">Tenant</label>
            <input
              v-model="devConfig.tenant"
              type="text"
              class="w-full px-2 py-1 text-sm border border-gray-300 rounded"
            />
          </div>
          <div class="flex items-center space-x-2">
            <input v-model="devConfig.mock" type="checkbox" id="mock" class="rounded" />
            <label for="mock" class="text-xs text-gray-600">Mock Mode</label>
          </div>
        </div>
      </div>
    </form>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch, onMounted } from 'vue'
import { isDevMode } from '@/lib/config'
import type { RuntimeConfig } from '@/lib/types'

interface Props {
  question: string
  loading: boolean
  error: string | null
}

interface Emits {
  (e: 'submit', question: string): void
  (e: 'update:question', question: string): void
  (e: 'dev-config-change', config: RuntimeConfig): void
}

const props = defineProps<Props>()
const emit = defineEmits<Emits>()

const inputRef = ref<HTMLInputElement>()
const localQuestion = ref(props.question)
const showDevControls = computed(() => isDevMode())

// Dev config
const devConfig = ref<RuntimeConfig>({
  apiBase: 'http://localhost:3000/api/v1',
  tenant: 'demo',
  pubKey: 'pub_demo',
  mock: false,
})

// Load dev config from localStorage
onMounted(() => {
  if (showDevControls.value) {
    try {
      const stored = localStorage.getItem('nfq.dev')
      if (stored) {
        devConfig.value = { ...devConfig.value, ...JSON.parse(stored) }
      }
    } catch (error) {
      console.warn('Failed to load dev config:', error)
    }
  }
})

// Watch for changes and emit
watch(localQuestion, newValue => {
  emit('update:question', newValue)
})

watch(
  devConfig,
  newConfig => {
    emit('dev-config-change', newConfig)
    // Persist to localStorage
    try {
      localStorage.setItem('nfq.dev', JSON.stringify(newConfig))
    } catch (error) {
      console.warn('Failed to save dev config:', error)
    }
  },
  { deep: true }
)

function handleSubmit() {
  if (localQuestion.value.trim() && !props.loading) {
    emit('submit', localQuestion.value.trim())
    // Clear input after submission
    localQuestion.value = ''
  }
}

// Focus input on mount
onMounted(() => {
  inputRef.value?.focus()
})
</script>
