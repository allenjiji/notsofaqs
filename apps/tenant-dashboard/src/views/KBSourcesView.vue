<template>
  <div class="px-4 py-6 sm:px-0">
    <!-- Header -->
    <div class="mb-8">
      <div class="flex justify-between items-center">
        <div>
          <h1 class="text-2xl font-bold text-gray-900">Knowledge Base Sources</h1>
          <p class="mt-1 text-sm text-gray-600">
            Manage your knowledge base sources and trigger ingestion
          </p>
        </div>
        <button
          @click="showAddModal = true"
          class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium"
        >
          Add Source
        </button>
      </div>
    </div>

    <!-- KB Sources list -->
    <div v-if="kbSourcesStore.loading" class="text-center py-8">
      <div class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-blue-600"></div>
      <p class="mt-2 text-sm text-gray-600">Loading knowledge base sources...</p>
    </div>

    <div v-else-if="kbSourcesStore.kbSources.length === 0" class="text-center py-12">
      <svg class="mx-auto h-12 w-12 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
      </svg>
      <h3 class="mt-2 text-sm font-medium text-gray-900">No knowledge base sources</h3>
      <p class="mt-1 text-sm text-gray-500">Get started by adding your first knowledge base source.</p>
      <div class="mt-6">
        <button
          @click="showAddModal = true"
          class="bg-blue-600 hover:bg-blue-700 text-white px-4 py-2 rounded-md text-sm font-medium"
        >
          Add Source
        </button>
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
                    <svg class="h-6 w-6 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                      <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                    </svg>
                  </div>
                </div>
                <div class="ml-4">
                  <div class="text-sm font-medium text-gray-900">
                    {{ kbSource.filename || kbSource.url || 'Unknown Source' }}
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

    <!-- Add Source Modal -->
    <div v-if="showAddModal" class="fixed inset-0 bg-gray-600 bg-opacity-50 overflow-y-auto h-full w-full z-50">
      <div class="relative top-20 mx-auto p-5 border w-96 shadow-lg rounded-md bg-white">
        <div class="mt-3">
          <h3 class="text-lg font-medium text-gray-900 mb-4">Add Knowledge Base Source</h3>
          <form @submit.prevent="handleAddSource">
            <div class="mb-4">
              <label for="kind" class="block text-sm font-medium text-gray-700 mb-2">
                Source Type
              </label>
              <select
                id="kind"
                v-model="newSource.kind"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                required
              >
                <option value="">Select type</option>
                <option value="url">URL</option>
                <option value="file">File Upload</option>
                <option value="text">Text Content</option>
              </select>
            </div>

            <div v-if="newSource.kind === 'url'" class="mb-4">
              <label for="url" class="block text-sm font-medium text-gray-700 mb-2">
                URL
              </label>
              <input
                id="url"
                v-model="newSource.url"
                type="url"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                placeholder="https://example.com/document.pdf"
                required
              />
            </div>

            <div v-if="newSource.kind === 'text'" class="mb-4">
              <label for="content" class="block text-sm font-medium text-gray-700 mb-2">
                Text Content
              </label>
              <textarea
                id="content"
                v-model="newSource.content"
                rows="4"
                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-blue-500 focus:border-blue-500"
                placeholder="Enter your text content here..."
                required
              ></textarea>
            </div>

            <div class="flex justify-end space-x-3">
              <button
                type="button"
                @click="showAddModal = false"
                class="px-4 py-2 text-sm font-medium text-gray-700 bg-gray-200 hover:bg-gray-300 rounded-md"
              >
                Cancel
              </button>
              <button
                type="submit"
                :disabled="adding"
                class="px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-md disabled:opacity-50"
              >
                {{ adding ? 'Adding...' : 'Add Source' }}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useKBSourcesStore } from '@/stores/kbSources'

const kbSourcesStore = useKBSourcesStore()

const showAddModal = ref(false)
const adding = ref(false)

const newSource = ref({
  kind: '',
  url: '',
  content: ''
})

function formatDate(dateString: string): string {
  const date = new Date(dateString)
  return date.toLocaleDateString() + ' ' + date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
}

async function handleAddSource() {
  adding.value = true
  try {
    const sourceData: any = {
      kind: newSource.value.kind
    }

    if (newSource.value.kind === 'url') {
      sourceData.url = newSource.value.url
    } else if (newSource.value.kind === 'text') {
      sourceData.metadata = { content: newSource.value.content }
    }

    await kbSourcesStore.createKBSource(sourceData)
    showAddModal.value = false
    newSource.value = { kind: '', url: '', content: '' }
  } catch (error) {
    console.error('Failed to add KB source:', error)
  } finally {
    adding.value = false
  }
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
</script>
