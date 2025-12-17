<template>
  <div class="qa-pair">
    <!-- Question -->
    <div class="question-section">
      <h3 class="question-heading">{{ question }}</h3>
      <div class="question-meta">
        <span class="question-time">{{ formatTime(timestamp) }}</span>
      </div>
    </div>

    <!-- Answer -->
    <div class="answer-section">
      <div v-if="loading" class="loading-state">
        <div class="flex items-center space-x-2">
          <div class="w-2 h-2 bg-blue-500 rounded-full animate-pulse"></div>
          <div
            class="w-2 h-2 bg-blue-500 rounded-full animate-pulse"
            style="animation-delay: 0.2s"
          ></div>
          <div
            class="w-2 h-2 bg-blue-500 rounded-full animate-pulse"
            style="animation-delay: 0.4s"
          ></div>
          <span class="text-sm text-gray-500 ml-2">Generating answer...</span>
        </div>
      </div>

      <div v-else-if="answer" class="answer-content">
        <div class="prose prose-slate max-w-none prose-sm" v-html="sanitizedAnswer"></div>

        <!-- Sources -->
        <div v-if="citations && citations.length > 0" class="sources-section">
          <div class="sources-label">Sources:</div>
          <div class="flex flex-wrap gap-2">
            <SourceChip v-for="citation in citations" :key="citation.n" :citation="citation" />
          </div>
        </div>
      </div>

      <div v-else-if="error" class="error-state">
        <div class="text-red-600 text-sm bg-red-50 p-3 rounded-lg">
          {{ error }}
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { Citation } from '@/lib/types'
import { sanitizeHtmlWithLinks } from '@/lib/sanitize'
import SourceChip from './SourceChip.vue'

interface Props {
  question: string
  answer?: string
  citations?: Citation[]
  loading?: boolean
  error?: string
  timestamp: string
}

const props = defineProps<Props>()

const sanitizedAnswer = computed(() => {
  if (!props.answer) return ''
  return sanitizeHtmlWithLinks(props.answer)
})

function formatTime(timestamp: string): string {
  const date = new Date(timestamp)
  return date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
}
</script>

<style scoped>
.qa-pair {
  @apply mb-8;
}

.question-section {
  @apply mb-4;
}

.question-heading {
  @apply text-lg font-semibold text-gray-900 mb-2;
}

.question-meta {
  @apply flex items-center text-sm text-gray-500;
}

.question-time {
  @apply text-xs;
}

.answer-section {
  @apply ml-4;
}

.answer-content {
  @apply bg-gray-50 rounded-lg p-4;
}

.sources-section {
  @apply mt-4 pt-4 border-t border-gray-200;
}

.sources-label {
  @apply text-xs font-medium text-gray-600 mb-2;
}

.loading-state {
  @apply bg-gray-50 rounded-lg p-4;
}

.error-state {
  @apply bg-red-50 rounded-lg p-4;
}
</style>
