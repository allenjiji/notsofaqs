<template>
  <div class="px-4 py-6 sm:px-0">
    <!-- Header -->
    <div class="mb-8">
      <h1 class="text-2xl font-bold text-gray-900">Widget Configuration</h1>
      <p class="mt-1 text-sm text-gray-600">
        Customize your widget's appearance and behavior
      </p>
    </div>

    <!-- Loading state -->
    <div v-if="widgetConfigStore.loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading widget configuration...</p>
    </div>

    <!-- Widget config form -->
    <div v-else class="max-w-3xl">
      <form @submit.prevent="handleSaveConfig" class="space-y-6">
        <div class="bg-white shadow sm:rounded-lg">
          <div class="px-4 py-5 sm:p-6">
            <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
              Appearance Settings
            </h3>

            <div class="grid grid-cols-1 gap-6 sm:grid-cols-2">
              <div>
                <label for="primary_color" class="block text-sm font-medium text-gray-700">
                  Primary Color
                </label>
                <div class="mt-1 flex items-center space-x-3">
                  <input
                    id="primary_color"
                    v-model="form.primary_color"
                    type="color"
                    class="h-10 w-16 border border-gray-300 rounded-md"
                  />
                  <input
                    v-model="form.primary_color"
                    type="text"
                    class="flex-1 px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                    placeholder="#4f46e5"
                  />
                </div>
              </div>

              <div>
                <label for="secondary_color" class="block text-sm font-medium text-gray-700">
                  Secondary Color
                </label>
                <div class="mt-1 flex items-center space-x-3">
                  <input
                    id="secondary_color"
                    v-model="form.secondary_color"
                    type="color"
                    class="h-10 w-16 border border-gray-300 rounded-md"
                  />
                  <input
                    v-model="form.secondary_color"
                    type="text"
                    class="flex-1 px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                    placeholder="#ffffff"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>

        <div class="bg-white shadow sm:rounded-lg">
          <div class="px-4 py-5 sm:p-6">
            <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
              Widget Behavior
            </h3>

            <div class="space-y-6">
              <div>
                <label for="theme" class="block text-sm font-medium text-gray-700">
                  Theme
                </label>
                <select
                  id="theme"
                  v-model="form.theme"
                  class="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                >
                  <option value="light">Light</option>
                  <option value="dark">Dark</option>
                  <option value="auto">Auto</option>
                </select>
              </div>

              <div>
                <label for="position" class="block text-sm font-medium text-gray-700">
                  Position
                </label>
                <select
                  id="position"
                  v-model="form.position"
                  class="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                >
                  <option value="bottom-right">Bottom Right</option>
                  <option value="bottom-left">Bottom Left</option>
                  <option value="top-right">Top Right</option>
                  <option value="top-left">Top Left</option>
                </select>
              </div>

              <div>
                <label for="button_text" class="block text-sm font-medium text-gray-700">
                  Button Text
                </label>
                <input
                  id="button_text"
                  v-model="form.button_text"
                  type="text"
                  class="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                  placeholder="Ask AI"
                />
              </div>

              <div>
                <label for="welcome_message" class="block text-sm font-medium text-gray-700">
                  Welcome Message
                </label>
                <textarea
                  id="welcome_message"
                  v-model="form.welcome_message"
                  rows="3"
                  class="mt-1 block w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                  placeholder="Hello! How can I help you today?"
                ></textarea>
              </div>
            </div>
          </div>
        </div>

        <!-- Preview -->
        <div class="bg-white shadow sm:rounded-lg">
          <div class="px-4 py-5 sm:p-6">
            <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">
              Preview
            </h3>
            <div class="border border-gray-200 rounded-lg p-4 bg-gray-50">
              <div class="text-sm text-gray-600 mb-2">Widget Preview:</div>
              <div class="inline-flex items-center px-4 py-2 rounded-lg text-white text-sm font-medium" :style="{ backgroundColor: form.primary_color }">
                {{ form.button_text || 'Ask AI' }}
              </div>
            </div>
          </div>
        </div>

        <!-- Save button -->
        <div class="flex justify-end">
          <button
            type="submit"
            :disabled="saving"
            class="bg-blue-600 hover:bg-blue-700 text-white px-6 py-2 rounded-md text-sm font-medium disabled:opacity-50"
          >
            {{ saving ? 'Saving...' : 'Save Configuration' }}
          </button>
        </div>
      </form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useWidgetConfigStore } from '@/stores/widgetConfig'

const widgetConfigStore = useWidgetConfigStore()

const saving = ref(false)

const form = ref({
  theme: 'light',
  position: 'bottom-right',
  primary_color: '#4f46e5',
  secondary_color: '#ffffff',
  button_text: 'Ask AI',
  welcome_message: 'Hello! How can I help you today?'
})

async function handleSaveConfig() {
  saving.value = true
  try {
    await widgetConfigStore.updateWidgetConfig(form.value)
    // Show success message
    alert('Widget configuration saved successfully!')
  } catch (error) {
    console.error('Failed to save widget config:', error)
    alert('Failed to save widget configuration. Please try again.')
  } finally {
    saving.value = false
  }
}

onMounted(async () => {
  await widgetConfigStore.fetchWidgetConfig()

  // Populate form with existing config
  if (widgetConfigStore.widgetConfig) {
    form.value = {
      theme: widgetConfigStore.widgetConfig.theme,
      position: widgetConfigStore.widgetConfig.position,
      primary_color: widgetConfigStore.widgetConfig.primary_color,
      secondary_color: widgetConfigStore.widgetConfig.secondary_color,
      button_text: widgetConfigStore.widgetConfig.button_text,
      welcome_message: widgetConfigStore.widgetConfig.welcome_message
    }
  }
})
</script>
