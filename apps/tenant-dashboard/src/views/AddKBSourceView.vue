<template>
  <div class="p-6">
    <!-- Header -->
    <div class="mb-8">
      <div class="flex items-center justify-between">
        <div>
          <nav class="flex" aria-label="Breadcrumb">
            <ol class="flex items-center space-x-4">
              <li>
                <div>
                  <router-link to="/manage/kb-sources" class="text-gray-400 hover:text-gray-500">
                    <svg class="flex-shrink-0 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                      <path
                        fill-rule="evenodd"
                        d="M12.707 5.293a1 1 0 010 1.414L9.414 10l3.293 3.293a1 1 0 01-1.414 1.414l-4-4a1 1 0 010-1.414l4-4a1 1 0 011.414 0z"
                        clip-rule="evenodd"
                      />
                    </svg>
                    <span class="sr-only">Back</span>
                  </router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg
                    class="flex-shrink-0 h-5 w-5 text-gray-300"
                    fill="currentColor"
                    viewBox="0 0 20 20"
                  >
                    <path
                      fill-rule="evenodd"
                      d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"
                      clip-rule="evenodd"
                    />
                  </svg>
                  <router-link
                    to="/manage/kb-sources"
                    class="ml-4 text-sm font-medium text-gray-500 hover:text-gray-700"
                  >
                    Knowledge Base Sources
                  </router-link>
                </div>
              </li>
              <li>
                <div class="flex items-center">
                  <svg
                    class="flex-shrink-0 h-5 w-5 text-gray-300"
                    fill="currentColor"
                    viewBox="0 0 20 20"
                  >
                    <path
                      fill-rule="evenodd"
                      d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z"
                      clip-rule="evenodd"
                    />
                  </svg>
                  <span class="ml-4 text-sm font-medium text-gray-500" aria-current="page">
                    Add Source
                  </span>
                </div>
              </li>
            </ol>
          </nav>
          <h1 class="mt-4 text-2xl font-bold text-gray-900">Add Knowledge Base Source</h1>
          <p class="mt-1 text-sm text-gray-600">
            Upload documents, add URLs, or provide text content to build your knowledge base
          </p>
        </div>
      </div>
    </div>

    <!-- Always present container for NeetoForm (hidden when not needed) -->
    <div id="inline-embed-container" style="display: none"></div>

    <!-- Loading state -->
    <div v-if="loading" class="text-center py-12">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading form...</p>
    </div>

    <!-- Error state -->
    <div v-else-if="error" class="bg-red-50 border border-red-200 rounded-md p-4 mb-6">
      <div class="flex">
        <div class="flex-shrink-0">
          <svg class="h-5 w-5 text-red-400" fill="currentColor" viewBox="0 0 20 20">
            <path
              fill-rule="evenodd"
              d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z"
              clip-rule="evenodd"
            />
          </svg>
        </div>
        <div class="ml-3">
          <h3 class="text-sm font-medium text-red-800">Error loading form</h3>
          <div class="mt-2 text-sm text-red-700">
            <p>{{ error }}</p>
          </div>
          <div class="mt-4">
            <button
              @click="loadNeetoForm"
              class="bg-red-100 px-3 py-2 rounded-md text-sm font-medium text-red-800 hover:bg-red-200"
            >
              Try Again
            </button>
          </div>
        </div>
      </div>
    </div>

    <!-- NeetoForm container -->
    <div v-else class="bg-white shadow rounded-lg">
      <div>
        <div style="width: 100%; min-height: 600px" id="neetoform-display-container">
          <!-- NeetoForm widget will be moved here after initialization -->
        </div>
      </div>
    </div>

    <!-- Success message -->
    <div
      v-if="showSuccess"
      class="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50"
    >
      <div class="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
        <div class="mt-3 text-center">
          <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-100">
            <svg
              class="h-6 w-6 text-green-600"
              fill="none"
              stroke="currentColor"
              viewBox="0 0 24 24"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M5 13l4 4L19 7"
              ></path>
            </svg>
          </div>
          <h3 class="text-lg font-medium text-gray-900 mt-4">Success!</h3>
          <div class="mt-2">
            <p class="text-sm text-gray-500">
              Your knowledge base sources have been added successfully. They will be processed and
              available shortly.
            </p>
          </div>
          <div class="mt-6">
            <button
              @click="goBack"
              class="w-full bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium"
            >
              Back to Knowledge Base Sources
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted, nextTick, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

// Declare global neetoForm
declare global {
  interface Window {
    neetoForm: {
      embed: (config: any) => void
      q?: any[]
    }
  }
}

const router = useRouter()
const authStore = useAuthStore()

const loading = ref(true)
const error = ref('')
const showSuccess = ref(false)
const neetoFormLoaded = ref(false)

function goBack() {
  router.push('/manage/kb-sources')
}

function loadNeetoForm() {
  loading.value = true
  error.value = ''

  // Clear any existing form
  const container = document.getElementById('inline-embed-container')
  if (container) {
    container.innerHTML = ''
  }

  // Check if user email is available
  if (!authStore.user?.email) {
    error.value = 'User email not available. Please log in again.'
    loading.value = false
    return
  }

  // Load NeetoForm scripts
  if (!window.neetoForm) {
    window.neetoForm = {
      embed: function () {
        ;(window.neetoForm.q = window.neetoForm.q || []).push(arguments)
      },
    }
  }

  // Load the embed script if not already loaded
  if (!document.querySelector('script[src*="embed.js"]')) {
    const script = document.createElement('script')
    script.async = true
    script.src = 'https://allencor.neetoform.com/javascript/embed.js'
    script.onload = () => {
      initializeForm()
    }
    script.onerror = () => {
      error.value =
        'Failed to load the form script. Please check your internet connection and try again.'
      loading.value = false
    }
    document.head.appendChild(script)
  } else {
    // Script already loaded, initialize immediately
    initializeForm()
  }
}

function initializeForm(retryCount = 0) {
  try {
    // Ensure the DOM element exists
    const container = document.getElementById('inline-embed-container')
    if (!container) {
      if (retryCount < 3) {
        setTimeout(() => initializeForm(retryCount + 1), 500)
        return
      }
      throw new Error('Form container element not found after retries')
    }

    if (!window.neetoForm) {
      throw new Error('NeetoForm not available')
    }

    // Clear any existing content
    container.innerHTML = ''

    window.neetoForm.embed({
      type: 'inline',
      id: import.meta.env.PROD
        ? 'a0cbe1ba-8c54-4f43-beaf-c0d503b5cc20'
        : 'e99082c1-fce2-423c-8341-3f3f58a77e3e',
      organization: 'allencor',
      elementSelector: '#inline-embed-container',
      styles: 'height: 100%; width: 100%;',
      queryParams: {
        dynamicHeight: true,
        email: authStore.user?.email,
        tenant_id: authStore.tenant?.id,
      },
    })

    // Wait a bit for the form to render, then move it to the display container
    setTimeout(() => {
      const displayContainer = document.getElementById('neetoform-display-container')
      if (displayContainer && container.children.length > 0) {
        // Move all children from hidden container to display container
        while (container.firstChild) {
          displayContainer.appendChild(container.firstChild)
        }
      }
    }, 1000)

    neetoFormLoaded.value = true
    loading.value = false
  } catch (err) {
    error.value = `Failed to initialize the form: ${err instanceof Error ? err.message : 'Unknown error'}. Please try again.`
    loading.value = false
  }
}

// Listen for form submission success
function handleFormSuccess() {
  showSuccess.value = true
  setTimeout(() => {
    goBack()
  }, 3000)
}

// Watch for when error is cleared to retry loading
watch(error, newError => {
  if (!newError && !neetoFormLoaded.value) {
    setTimeout(() => loadNeetoForm(), 100)
  }
})

onMounted(async () => {
  // Wait for DOM to be fully rendered
  await nextTick()

  // Wait a bit to ensure auth store is fully loaded
  await new Promise(resolve => setTimeout(resolve, 100))

  loadNeetoForm()

  // Listen for custom events from NeetoForm (if they provide any)
  window.addEventListener('neetoform:success', handleFormSuccess)
})

onUnmounted(() => {
  window.removeEventListener('neetoform:success', handleFormSuccess)
})
</script>
