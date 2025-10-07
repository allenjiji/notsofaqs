<template>
  <div class="bg-white border border-gray-200 rounded-lg shadow-sm animate-pulse">
    <!-- Header skeleton -->
    <div class="flex items-center justify-between p-4 border-b border-gray-100">
      <div class="flex items-center space-x-2">
        <div class="w-2 h-2 bg-gray-200 rounded-full"></div>
        <div class="w-12 h-3 bg-gray-200 rounded"></div>
      </div>
      <div class="w-8 h-3 bg-gray-200 rounded"></div>
    </div>

    <!-- Content skeleton -->
    <div class="p-4 space-y-3">
      <div class="space-y-2">
        <div class="h-4 bg-gray-200 rounded w-full"></div>
        <div class="h-4 bg-gray-200 rounded w-5/6"></div>
        <div class="h-4 bg-gray-200 rounded w-4/6"></div>
      </div>

      <div class="space-y-2">
        <div class="h-4 bg-gray-200 rounded w-full"></div>
        <div class="h-4 bg-gray-200 rounded w-3/4"></div>
      </div>

      <div class="space-y-2">
        <div class="h-4 bg-gray-200 rounded w-full"></div>
        <div class="h-4 bg-gray-200 rounded w-2/3"></div>
      </div>
    </div>

    <!-- Sources skeleton -->
    <div class="px-4 pb-4">
      <div class="flex space-x-2">
        <div class="w-16 h-6 bg-gray-200 rounded-full"></div>
        <div class="w-20 h-6 bg-gray-200 rounded-full"></div>
        <div class="w-14 h-6 bg-gray-200 rounded-full"></div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
// No props or logic needed for skeleton component
</script>
