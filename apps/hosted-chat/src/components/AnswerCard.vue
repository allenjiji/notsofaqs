<template>
  <article class="bg-white border border-gray-200 rounded-lg shadow-sm">
    <!-- Header with confidence -->
    <div class="flex items-center justify-between p-4 border-b border-gray-100">
      <div class="flex items-center space-x-2">
        <div class="w-2 h-2 rounded-full" :style="{ backgroundColor: 'var(--nfq-primary)' }"></div>
        <span class="text-sm text-gray-500">Answer</span>
      </div>
      <div class="flex items-center space-x-2">
        <span class="text-xs text-gray-400">{{ formatConfidence(confidence) }}</span>
        <button
          @click="copyAnswer"
          class="text-xs text-gray-400 hover:text-gray-600 transition-colors"
          :disabled="copying"
          aria-label="Copy answer"
        >
          {{ copying ? 'Copied!' : 'Copy' }}
        </button>
      </div>
    </div>

    <!-- Answer content -->
    <div class="p-4">
      <div class="prose prose-slate max-w-none prose-sm" v-html="sanitizedHtml"></div>
    </div>

    <!-- Sources -->
    <div v-if="citations.length > 0" class="px-4 pb-4">
      <div class="flex flex-wrap gap-2">
        <SourceChip v-for="citation in citations" :key="citation.n" :citation="citation" />
      </div>
    </div>
  </article>
</template>

<script setup lang="ts">
import { ref, computed } from 'vue'
import type { Citation } from '@/lib/types'
import { sanitizeHtmlWithLinks } from '@/lib/sanitize'
import { copyHtml, formatConfidence } from '@/lib/util'
import SourceChip from './SourceChip.vue'

interface Props {
  answerHtml: string
  citations: Citation[]
  confidence: number
}

const props = defineProps<Props>()

const copying = ref(false)

const sanitizedHtml = computed(() => {
  return sanitizeHtmlWithLinks(props.answerHtml)
})

async function copyAnswer() {
  copying.value = true
  try {
    await copyHtml(props.answerHtml)
  } catch (error) {
    console.error('Failed to copy answer:', error)
  } finally {
    setTimeout(() => {
      copying.value = false
    }, 1000)
  }
}
</script>
