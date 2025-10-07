<template>
  <a
    :href="citation.source"
    target="_blank"
    rel="noopener noreferrer"
    class="inline-flex items-center px-2 py-1 text-xs font-medium rounded-full border transition-colors hover:shadow-sm"
    :class="chipClasses"
  >
    <span class="mr-1">[{{ citation.n }}]</span>
    <span class="truncate max-w-32">{{ citation.title || 'Source' }}</span>
  </a>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { Citation } from '@/lib/types'

interface Props {
  citation: Citation
}

const _props = defineProps<Props>()

const chipClasses = computed(() => {
  return [
    'border-gray-200',
    'text-gray-600',
    'bg-gray-50',
    'hover:bg-gray-100',
    'hover:border-gray-300',
  ]
})
</script>
