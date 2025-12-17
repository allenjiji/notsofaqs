<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Header with logout button -->
    <div class="flex justify-end p-4">
      <button
        v-if="authStore.isAuthenticated"
        @click="logout"
        class="text-sm text-gray-600 hover:text-gray-900 px-3 py-2 rounded-md border border-gray-300 hover:border-gray-400 transition-colors"
      >
        Logout
      </button>
    </div>

    <div class="flex flex-col justify-center py-12 sm:px-6 lg:px-8">
      <div class="sm:mx-auto sm:w-full sm:max-w-md">
        <div class="text-center">
          <h1 class="text-3xl font-bold text-gray-900">Create Your App</h1>
          <p class="mt-2 text-sm text-gray-600">
            Set up your organization and start building your AI-powered FAQ system
          </p>
        </div>
      </div>

      <div class="mt-8 sm:mx-auto sm:w-full sm:max-w-md">
        <div class="bg-white py-8 px-4 shadow sm:rounded-lg sm:px-10">
          <!-- Loading State -->
          <div v-if="authStore.loading" class="text-center">
            <div class="animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600 mx-auto"></div>
            <p class="mt-2 text-sm text-gray-600">Loading...</p>
          </div>

          <!-- Not Authenticated -->
          <div v-else-if="!authStore.isAuthenticated" class="text-center">
            <div class="mb-4">
              <svg
                class="mx-auto h-12 w-12 text-gray-400"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M12 15v2m-6 4h12a2 2 0 002-2v-6a2 2 0 00-2-2H6a2 2 0 00-2 2v6a2 2 0 002 2zm10-10V7a4 4 0 00-8 0v4h8z"
                />
              </svg>
            </div>
            <h3 class="text-lg font-medium text-gray-900 mb-2">Authentication Required</h3>
            <p class="text-sm text-gray-600 mb-4">Please sign in to create your organization</p>
            <button
              @click="signIn"
              class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
            >
              Sign In
            </button>
          </div>

          <!-- Already Has Tenant -->
          <div v-else-if="authStore.hasTenant" class="text-center">
            <div class="mb-6">
              <svg
                class="mx-auto h-12 w-12 text-green-400"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M5 13l4 4L19 7"
                />
              </svg>
            </div>

            <h3 class="text-lg font-medium text-gray-900 mb-4">Your Organization</h3>

            <!-- Tenant Information Card -->
            <div class="bg-gray-50 rounded-lg p-4 mb-6 text-left">
              <div class="flex items-center mb-3">
                <div
                  class="w-4 h-4 rounded-full mr-3"
                  :style="{ backgroundColor: authStore.user?.tenant?.primary_color || '#3b82f6' }"
                ></div>
                <h4 class="text-lg font-semibold text-gray-900">
                  {{ authStore.user?.tenant?.name }}
                </h4>
              </div>

              <div class="space-y-2 text-sm text-gray-600">
                <div class="flex justify-between">
                  <span class="font-medium">Organization Subdomain:</span>
                  <span class="font-mono">{{ getSubdomainUrl() }}</span>
                </div>

                <div class="flex justify-between">
                  <span class="font-medium">Plan:</span>
                  <span class="capitalize">{{ authStore.user?.tenant?.plan || 'Free' }}</span>
                </div>

                <div class="flex justify-between">
                  <span class="font-medium">Status:</span>
                  <span class="capitalize text-green-600">{{
                    authStore.user?.tenant?.status || 'Active'
                  }}</span>
                </div>

                <div class="flex justify-between">
                  <span class="font-medium">Created:</span>
                  <span>{{ formatDate(authStore.user?.tenant?.created_at) }}</span>
                </div>
              </div>
            </div>

            <div class="space-y-3">
              <button
                @click="goToDashboard"
                class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                Go to Dashboard
              </button>

              <button
                @click="logout"
                class="w-full flex justify-center py-2 px-4 border border-gray-300 rounded-md shadow-sm text-sm font-medium text-gray-700 bg-white hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                Sign Out
              </button>
            </div>
          </div>

          <!-- Tenant Creation Form -->
          <form v-else @submit.prevent="handleSubmit" class="space-y-6">
            <div>
              <label for="name" class="block text-sm font-medium text-gray-700">
                Organization Name
              </label>
              <div class="mt-1">
                <input
                  id="name"
                  v-model="form.name"
                  type="text"
                  required
                  class="appearance-none block w-full px-3 py-2 border border-gray-300 rounded-md placeholder-gray-400 focus:outline-none focus:ring-blue-500 focus:border-blue-500 sm:text-sm"
                  placeholder="My Awesome Company"
                />
              </div>
            </div>

            <div>
              <label for="slug" class="block text-sm font-medium text-gray-700">
                Organization Subdomain
              </label>
              <div class="mt-1 flex rounded-md shadow-sm">
                <span
                  class="inline-flex items-center px-3 rounded-l-md border border-r-0 border-gray-300 bg-gray-50 text-gray-500 text-sm"
                >
                  {{ getBaseUrl() }}/
                </span>
                <input
                  id="slug"
                  v-model="form.slug"
                  type="text"
                  required
                  @input="validateSlug"
                  class="flex-1 min-w-0 block w-full px-3 py-2 rounded-none rounded-r-md border border-gray-300 focus:ring-blue-500 focus:border-blue-500 sm:text-sm"
                  placeholder="my-awesome-company"
                />
              </div>
              <div v-if="tenantStore.slugValidation" class="mt-1">
                <p
                  :class="[
                    'text-sm',
                    tenantStore.slugValidation.valid ? 'text-green-600' : 'text-red-600',
                  ]"
                >
                  {{ tenantStore.slugValidation.message }}
                </p>
              </div>
              <p class="mt-1 text-xs text-gray-500">
                Use only lowercase letters, numbers, and hyphens. This will create your
                organization's subdomain.
              </p>
            </div>

            <!-- Error Message -->
            <div v-if="tenantStore.error" class="rounded-md bg-red-50 p-4">
              <div class="flex">
                <div class="flex-shrink-0">
                  <svg class="h-5 w-5 text-red-400" viewBox="0 0 20 20" fill="currentColor">
                    <path
                      fill-rule="evenodd"
                      d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z"
                      clip-rule="evenodd"
                    />
                  </svg>
                </div>
                <div class="ml-3">
                  <h3 class="text-sm font-medium text-red-800">
                    {{ tenantStore.error }}
                  </h3>
                </div>
              </div>
            </div>

            <div>
              <button
                type="submit"
                :disabled="tenantStore.loading || !isFormValid"
                class="w-full flex justify-center py-2 px-4 border border-transparent rounded-md shadow-sm text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500 disabled:opacity-50 disabled:cursor-not-allowed"
              >
                <span v-if="tenantStore.loading" class="flex items-center">
                  <svg
                    class="animate-spin -ml-1 mr-3 h-5 w-5 text-white"
                    xmlns="http://www.w3.org/2000/svg"
                    fill="none"
                    viewBox="0 0 24 24"
                  >
                    <circle
                      class="opacity-25"
                      cx="12"
                      cy="12"
                      r="10"
                      stroke="currentColor"
                      stroke-width="4"
                    ></circle>
                    <path
                      class="opacity-75"
                      fill="currentColor"
                      d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                    ></path>
                  </svg>
                  Creating...
                </span>
                <span v-else>Create Organization</span>
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useAuthStore } from '../stores/auth'
import { useTenantStore } from '../stores/tenant'
import type { TenantCreationForm } from '../types'

const authStore = useAuthStore()
const tenantStore = useTenantStore()

const form = ref<TenantCreationForm>({
  name: '',
  slug: '',
})

const isFormValid = computed(() => {
  return (
    form.value.name.trim() && form.value.slug.trim() && tenantStore.slugValidation?.valid !== false
  )
})

onMounted(async () => {
  await authStore.loadUser()
})

function getBaseUrl() {
  const hostname = window.location.hostname
  if (hostname === 'localhost' || hostname.includes('.localhost')) {
    return 'http://localhost:3000'
  }
  return 'https://getaskaway.com'
}

function getSubdomainUrl() {
  const hostname = window.location.hostname
  const tenantSlug = authStore.user?.tenant?.slug

  if (!tenantSlug) return ''

  if (hostname === 'localhost' || hostname.includes('.localhost')) {
    return `http://${tenantSlug}.localhost:3000`
  }
  return `https://${tenantSlug}.getaskaway.com`
}

function formatDate(dateString: string | undefined) {
  if (!dateString) return 'Unknown'
  const date = new Date(dateString)
  return date.toLocaleDateString('en-US', {
    year: 'numeric',
    month: 'long',
    day: 'numeric',
  })
}

async function validateSlug() {
  if (form.value.slug.trim()) {
    await tenantStore.validateSlug(form.value.slug.trim())
  } else {
    tenantStore.clearSlugValidation()
  }
}

async function handleSubmit() {
  if (!isFormValid.value) return

  const tenant = await tenantStore.createTenant(form.value)
  if (tenant) {
    // Reload user data to get the updated tenant information
    await authStore.checkAuth()

    // Redirect to tenant dashboard
    const hostname = window.location.hostname
    const dashboardUrl =
      hostname === 'localhost' || hostname.includes('.localhost')
        ? `http://localhost:3000/manage`
        : `https://getaskaway.com/manage`

    window.location.href = dashboardUrl
  }
}

async function signIn() {
  await authStore.login()
}

async function logout() {
  await authStore.auth0Logout()
}

function goToDashboard() {
  if (authStore.user?.tenant) {
    const subdomainUrl = getSubdomainUrl()
    window.location.href = `${subdomainUrl}/manage`
  }
}
</script>
