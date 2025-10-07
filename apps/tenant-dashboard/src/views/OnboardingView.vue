<template>
  <div class="px-4 py-6 sm:px-0">
    <!-- Header -->
    <div class="mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Widget Installation Guide</h1>
      <p class="mt-1 text-sm text-gray-600">
        Get your widget up and running on your website
      </p>
    </div>

    <!-- Loading state -->
    <div v-if="loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading installation guide...</p>
    </div>

    <!-- Installation guide -->
    <div v-else class="max-w-4xl space-y-8">
      <!-- Step 1: Get your API key -->
      <div class="bg-white shadow sm:rounded-lg">
        <div class="px-4 py-5 sm:p-6">
          <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
            Step 1: Your API Key
          </h3>
          <div class="bg-gray-50 rounded-md p-4">
            <div class="flex items-center justify-between">
              <div>
                <p class="text-sm font-medium text-gray-900">Public API Key</p>
                <p class="text-sm text-gray-500">Use this key in your widget installation</p>
              </div>
              <div class="flex items-center space-x-2">
                <code class="bg-white px-3 py-1 rounded border text-sm font-mono">{{ publicKey || 'Loading...' }}</code>
                <button
                  @click="copyToClipboard(publicKey)"
                  class="text-blue-600 hover:text-blue-500 text-sm font-medium"
                >
                  Copy
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Step 2: Choose installation method -->
      <div class="bg-white shadow sm:rounded-lg">
        <div class="px-4 py-5 sm:p-6">
          <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
            Step 2: Choose Installation Method
          </h3>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <!-- Modal Widget -->
            <div class="border border-gray-200 rounded-lg p-4">
              <h4 class="text-md font-medium text-gray-900 mb-2">Modal Widget</h4>
              <p class="text-sm text-gray-600 mb-4">
                A floating button that opens a chat modal when clicked. Perfect for most websites.
              </p>
              <div class="bg-gray-50 rounded-md p-3">
                <div class="flex items-center justify-between mb-2">
                  <span class="text-sm font-medium text-gray-700">Installation Code:</span>
                  <button
                    @click="copyToClipboard(installationSnippets?.modal)"
                    class="text-blue-600 hover:text-blue-500 text-sm font-medium"
                  >
                    Copy
                  </button>
                </div>
                <pre class="text-xs text-gray-600 overflow-x-auto"><code>{{ installationSnippets?.modal || 'Loading...' }}</code></pre>
              </div>
            </div>

            <!-- Inline Widget -->
            <div class="border border-gray-200 rounded-lg p-4">
              <h4 class="text-md font-medium text-gray-900 mb-2">Inline Widget</h4>
              <p class="text-sm text-gray-600 mb-4">
                Embeds the chat directly into your page content. Great for dedicated support pages.
              </p>
              <div class="bg-gray-50 rounded-md p-3">
                <div class="flex items-center justify-between mb-2">
                  <span class="text-sm font-medium text-gray-700">Installation Code:</span>
                  <button
                    @click="copyToClipboard(installationSnippets?.inline)"
                    class="text-blue-600 hover:text-blue-500 text-sm font-medium"
                  >
                    Copy
                  </button>
                </div>
                <pre class="text-xs text-gray-600 overflow-x-auto"><code>{{ installationSnippets?.inline || 'Loading...' }}</code></pre>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Step 3: Test your widget -->
      <div class="bg-white shadow sm:rounded-lg">
        <div class="px-4 py-5 sm:p-6">
          <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
            Step 3: Test Your Widget
          </h3>
          <div class="space-y-4">
            <p class="text-sm text-gray-600">
              After installing the widget code on your website, you can test it by:
            </p>
            <ul class="list-disc list-inside text-sm text-gray-600 space-y-2">
              <li>Visiting your website and looking for the widget button</li>
              <li>Clicking the button to open the chat interface</li>
              <li>Asking a question to test the AI responses</li>
              <li>Checking that the widget matches your configured theme and colors</li>
            </ul>
          </div>
        </div>
      </div>

      <!-- Step 4: Customize your widget -->
      <div class="bg-white shadow sm:rounded-lg">
        <div class="px-4 py-5 sm:p-6">
          <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
            Step 4: Customize Your Widget
          </h3>
          <div class="space-y-4">
            <p class="text-sm text-gray-600">
              You can customize your widget's appearance and behavior:
            </p>
            <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
              <div class="flex items-center space-x-3">
                <svg class="h-5 w-5 text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21a4 4 0 01-4-4V5a2 2 0 012-2h4a2 2 0 012 2v12a4 4 0 01-4 4zM21 5a2 2 0 00-2-2h-4a2 2 0 00-2 2v12a4 4 0 004 4h4a2 2 0 002-2V5z" />
                </svg>
                <span class="text-sm text-gray-700">Change colors and theme</span>
              </div>
              <div class="flex items-center space-x-3">
                <svg class="h-5 w-5 text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6V4m0 2a2 2 0 100 4m0-4a2 2 0 110 4m-6 8a2 2 0 100-4m0 4a2 2 0 100 4m0-4v2m0-6V4m6 6v10m6-2a2 2 0 100-4m0 4a2 2 0 100 4m0-4v2m0-6V4" />
                </svg>
                <span class="text-sm text-gray-700">Adjust position and behavior</span>
              </div>
              <div class="flex items-center space-x-3">
                <svg class="h-5 w-5 text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z" />
                </svg>
                <span class="text-sm text-gray-700">Customize welcome message</span>
              </div>
              <div class="flex items-center space-x-3">
                <svg class="h-5 w-5 text-blue-500" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                </svg>
                <span class="text-sm text-gray-700">Add knowledge base sources</span>
              </div>
            </div>
            <div class="pt-4">
              <router-link
                to="/widget-config"
                class="inline-flex items-center px-4 py-2 border border-transparent text-sm font-medium rounded-md text-blue-600 bg-blue-100 hover:bg-blue-200"
              >
                Go to Widget Configuration
              </router-link>
            </div>
          </div>
        </div>
      </div>

      <!-- Support -->
      <div class="bg-blue-50 border border-blue-200 rounded-lg p-6">
        <div class="flex">
          <div class="flex-shrink-0">
            <svg class="h-5 w-5 text-blue-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
              <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 16h-1v-4h-1m1-4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
            </svg>
          </div>
          <div class="ml-3">
            <h3 class="text-sm font-medium text-blue-800">Need Help?</h3>
            <div class="mt-2 text-sm text-blue-700">
              <p>If you run into any issues with the widget installation or configuration, please check:</p>
              <ul class="list-disc list-inside mt-2 space-y-1">
                <li>That your API key is correct and active</li>
                <li>That the widget script is loaded before the initialization code</li>
                <li>That your website allows external scripts to run</li>
                <li>That you have added some knowledge base sources</li>
              </ul>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useWidgetConfigStore } from '@/stores/widgetConfig'

const widgetConfigStore = useWidgetConfigStore()

const loading = ref(false)
const publicKey = ref<string | null>(null)
const installationSnippets = ref<{
  modal: string
  inline: string
} | null>(null)

async function copyToClipboard(text: string | null | undefined) {
  if (!text) return

  try {
    await navigator.clipboard.writeText(text)
    // You could add a toast notification here
    alert('Copied to clipboard!')
  } catch (err) {
    console.error('Failed to copy to clipboard:', err)
    alert('Failed to copy to clipboard')
  }
}

onMounted(async () => {
  loading.value = true
  try {
    await widgetConfigStore.fetchInstallationSnippets()
    publicKey.value = widgetConfigStore.publicKey
    installationSnippets.value = widgetConfigStore.installationSnippets
  } catch (error) {
    console.error('Failed to load installation guide:', error)
  } finally {
    loading.value = false
  }
})
</script>
