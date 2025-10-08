<template>
  <div class="min-h-screen flex items-center justify-center bg-gray-50">
    <div class="text-center">
      <div class="animate-spin rounded-full h-12 w-12 border-b-2 border-blue-600 mx-auto"></div>
      <p class="mt-4 text-gray-600">Completing sign in...</p>
      <p v-if="error" class="mt-2 text-red-600">{{ error }}</p>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'vue-toastification'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const toast = useToast()
const authStore = useAuthStore()

const error = ref('')

onMounted(async () => {
  try {
    await authStore.handleAuthCallback()
    toast.success('Welcome back!')
    router.push('/')
  } catch (err: any) {
    error.value = err.message || 'Authentication failed'
    toast.error(error.value)
    setTimeout(() => {
      router.push('/login')
    }, 3000)
  }
})
</script>
