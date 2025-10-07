<template>
  <div class="min-h-screen flex items-center justify-center bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
    <div class="max-w-md w-full space-y-8">
      <div>
        <h2 class="mt-6 text-center text-3xl font-extrabold text-gray-900">
          Sign in to your account
        </h2>
        <p class="mt-2 text-center text-sm text-gray-600">
          NotSoFAQs Admin Dashboard
        </p>
      </div>

      <Card class="p-8">
        <form class="space-y-6" @submit.prevent="handleLogin">
          <div>
            <Label for="email">Email address</Label>
            <Input
              id="email"
              v-model="form.email"
              type="email"
              required
              class="mt-1"
              placeholder="admin@notsofaq.com"
            />
          </div>

          <div>
            <Label for="password">Password</Label>
            <Input
              id="password"
              v-model="form.password"
              type="password"
              required
              class="mt-1"
              placeholder="••••••••"
            />
          </div>

          <div v-if="error" class="text-red-600 text-sm">
            {{ error }}
          </div>

          <Button
            type="submit"
            class="w-full"
            :disabled="loading"
          >
            {{ loading ? 'Signing in...' : 'Sign in' }}
          </Button>
        </form>
      </Card>

      <div class="text-center text-sm text-gray-600">
        <p>Demo credentials:</p>
        <p><strong>Email:</strong> admin@notsofaq.com</p>
        <p><strong>Password:</strong> password123</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'vue-toastification'
import { useAuthStore } from '@/stores/auth'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import Input from '@/components/ui/Input.vue'
import Label from '@/components/ui/Label.vue'

const router = useRouter()
const toast = useToast()
const authStore = useAuthStore()

const form = ref({
  email: 'admin@notsofaq.com',
  password: 'password123'
})

const error = ref('')
const loading = ref(false)

async function handleLogin() {
  error.value = ''
  loading.value = true

  try {
    await authStore.login(form.value.email, form.value.password)
    toast.success('Welcome back!')
    router.push('/')
  } catch (err: any) {
    error.value = err.response?.data?.error || 'Login failed. Please try again.'
    toast.error(error.value)
  } finally {
    loading.value = false
  }
}
</script>
