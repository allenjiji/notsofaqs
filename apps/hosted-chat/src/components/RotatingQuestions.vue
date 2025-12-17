<template>
  <div class="flex justify-center mt-8">
    <div class="rotating-questions">
      <div
        v-for="(question, index) in sampleQuestions"
        :key="index"
        :class="[
          'text-sm text-gray-600 cursor-pointer hover:text-gray-800',
          currentIndex === index ? 'fade-in' : 'fade-out',
        ]"
        @click="$emit('ask-sample', question)"
      >
        {{ question }}
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'

interface Emits {
  (e: 'ask-sample', question: string): void
}

defineEmits<Emits>()

const sampleQuestions = [
  'How do I integrate the widget?',
  'What plans do you offer?',
  'How do I get started?',
  'What are your pricing options?',
  'How can I contact support?',
  'What features are available?',
  'How do I customize the appearance?',
  'Is there a free trial?',
]

const currentIndex = ref(0)
let intervalId: number | null = null

onMounted(() => {
  // Start rotating questions every 2 seconds
  intervalId = window.setInterval(() => {
    currentIndex.value = (currentIndex.value + 1) % sampleQuestions.length
  }, 2000)
})

onUnmounted(() => {
  if (intervalId) {
    clearInterval(intervalId)
  }
})
</script>
