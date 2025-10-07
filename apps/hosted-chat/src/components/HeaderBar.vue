<template>
  <header class="sticky top-0 z-10 bg-white/80 backdrop-blur-md border-b border-gray-200">
    <div class="max-w-4xl mx-auto px-4 py-4">
      <!-- Empty header for spacing -->
    </div>
  </header>
</template>

<script setup lang="ts">
interface Props {
  tenant?: string
}

withDefaults(defineProps<Props>(), {
  tenant: 'demo',
})
</script>
