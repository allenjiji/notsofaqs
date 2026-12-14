<template>
  <!--
    A source is only a link when it actually is one. Uploaded documents carry a
    human-readable title rather than a URL, and rendering that as an href
    produces a broken relative link.
  -->
  <component
    :is="isLink ? 'a' : 'span'"
    v-bind="linkAttrs"
    class="inline-flex items-center gap-1 px-2 py-1 text-xs font-medium rounded-full border transition-colors"
    :class="chipClasses"
    :title="tooltip"
  >
    <span class="font-semibold">[{{ citation.n }}]</span>
    <span class="truncate max-w-80">{{ citation.title || citation.source || 'Source' }}</span>
  </component>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import type { Citation } from '@/lib/types'

interface Props {
  citation: Citation
}

const props = defineProps<Props>()

const isLink = computed(() => /^https?:\/\//i.test(props.citation.source || ''))

const linkAttrs = computed(() =>
  isLink.value
    ? { href: props.citation.source, target: '_blank', rel: 'noopener noreferrer' }
    : {}
)

// Sources the answer actually referenced are emphasised. Retrieval returns the
// top k passages whether the answer used them all or not, so showing them
// identically would overstate how grounded the answer is.
const chipClasses = computed(() =>
  props.citation.cited === false
    ? ['border-gray-200', 'text-gray-400', 'bg-white']
    : ['border-indigo-200', 'text-indigo-700', 'bg-indigo-50', 'hover:bg-indigo-100']
)

const tooltip = computed(() => {
  const parts: string[] = []
  if (props.citation.snippet) parts.push(props.citation.snippet)
  if (props.citation.cited === false) parts.push('(retrieved but not cited in the answer)')
  return parts.join('\n\n')
})
</script>
