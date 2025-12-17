<template>
  <div class="p-6">
    <!-- Header -->
    <div class="mb-8">
      <div class="flex justify-between items-center">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Knowledge Base Sources</h1>
          <p class="mt-1 text-sm text-gray-600">
            Manage your knowledge base sources and trigger ingestion
          </p>
        </div>
        <router-link
          to="/manage/kb-sources/add"
          class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium"
        >
          Add Source
        </router-link>
      </div>
    </div>

    <!-- KB Sources list -->
    <div v-if="kbSourcesStore.loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading knowledge base sources...</p>
    </div>

    <div v-else-if="kbSourcesStore.kbSources.length === 0" class="text-center py-12">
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
          d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
        />
      </svg>
      <h3 class="mt-2 text-sm font-medium text-gray-900">No knowledge base sources</h3>
      <p class="mt-1 text-sm text-gray-500">
        Get started by adding your first knowledge base source.
      </p>
      <div class="mt-6">
        <router-link
          to="/manage/kb-sources/add"
          class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium"
        >
          Add Source
        </router-link>
      </div>
    </div>

    <div v-else class="bg-white shadow overflow-hidden sm:rounded-md">
      <ul class="divide-y divide-gray-200">
        <li v-for="kbSource in kbSourcesStore.kbSources" :key="kbSource.id">
          <div class="px-4 py-4 sm:px-6">
            <div class="flex items-center justify-between">
              <div class="flex items-center">
                <div class="flex-shrink-0">
                  <div class="h-10 w-10 rounded-full bg-gray-200 flex items-center justify-center">
                    <svg
                      class="h-6 w-6 text-gray-400"
                      fill="none"
                      viewBox="0 0 24 24"
                      stroke="currentColor"
                    >
                      <path
                        stroke-linecap="round"
                        stroke-linejoin="round"
                        stroke-width="2"
                        d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                      />
                    </svg>
                  </div>
                </div>
                <div class="ml-4">
                  <div class="text-sm font-medium text-gray-900">
                    {{ kbSource.display_name || 'Unknown Source' }}
                  </div>
                  <div class="text-sm text-gray-500">
                    Type: {{ kbSource.kind }} | Status: {{ kbSource.status }}
                  </div>
                </div>
              </div>
              <div class="flex items-center space-x-2">
                <button
                  @click="ingestKBSource(kbSource.id)"
                  :disabled="kbSource.status === 'processing'"
                  class="text-blue-600 hover:text-blue-500 text-sm font-medium disabled:opacity-50"
                >
                  {{ kbSource.status === 'processing' ? 'Processing...' : 'Ingest' }}
                </button>
                <button
                  @click="deleteKBSource(kbSource.id)"
                  class="text-red-600 hover:text-red-500 text-sm font-medium"
                >
                  Delete
                </button>
              </div>
            </div>
            <div class="mt-2 text-xs text-gray-500">
              Added {{ formatDate(kbSource.created_at) }}
            </div>
          </div>
        </li>
      </ul>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, onActivated } from 'vue'
import { useKBSourcesStore } from '@/stores/kbSources'

const kbSourcesStore = useKBSourcesStore()

function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return (
    date.toLocaleDateString() +
    ' ' +
    date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  )
}

async function ingestKBSource(id: number) {
  try {
    await kbSourcesStore.ingestKBSource(id)
  } catch (error) {
    console.error('Failed to ingest KB source:', error)
  }
}

async function deleteKBSource(id: number) {
  if (confirm('Are you sure you want to delete this knowledge base source?')) {
    try {
      await kbSourcesStore.deleteKBSource(id)
    } catch (error) {
      console.error('Failed to delete KB source:', error)
    }
  }
}

onMounted(async () => {
  await kbSourcesStore.fetchKBSources()
})

// Refresh the list when the component becomes visible again
// This helps show newly added sources from the form
onActivated(async () => {
  await kbSourcesStore.fetchKBSources()
})
</script>
