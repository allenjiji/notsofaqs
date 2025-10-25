<template>
  <div class="min-h-screen bg-gray-50 flex flex-col justify-center py-12 sm:px-6 lg:px-8">
    <div class="sm:mx-auto sm:w-full sm:max-w-md">
      <div class="text-center">
        <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
        <h1 class="mt-4 text-xl font-semibold text-gray-900">Completing Sign In...</h1>
        <p class="mt-2 text-sm text-gray-600">
          Please wait while we set up your account
        </p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../stores/auth'

const router = useRouter()
const authStore = useAuthStore()

onMounted(async () => {
  try {
    // Handle Auth0 callback
    await authStore.handleAuthCallback()

    // Redirect to tenant creation page
    router.push('/create-app')
  } catch (error) {
    console.error('Callback error:', error)
    // Redirect to tenant creation page with error
    router.push('/create-app?error=auth_failed')
  }
})
</script>
