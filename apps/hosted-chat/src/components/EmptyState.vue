<template>
  <div class="max-w-4xl mx-auto px-4 py-12 text-center">
    <div class="max-w-2xl mx-auto">
      <!-- Rotating sample questions -->
      <RotatingQuestions @ask-sample="$emit('ask-sample', $event)" />
    </div>
  </div>
</template>

<script setup lang="ts">
import RotatingQuestions from './RotatingQuestions.vue'

interface Emits {
  (e: 'ask-sample', question: string): void
}

defineEmits<Emits>()
</script>
