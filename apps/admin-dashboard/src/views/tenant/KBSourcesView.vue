<template>
  <div>
    <div class="mb-8 flex items-center justify-between">
      <div>
        <h2 class="text-xl font-bold text-gray-900">Knowledge Base Sources</h2>
        <p class="mt-2 text-sm text-gray-600">
          Manage the knowledge sources for {{ tenant.name }}.
        </p>
      </div>
      <Button @click="showAddModal = true"> Add Source </Button>
    </div>

    <Card class="p-6">
      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading sources...</p>
      </div>

      <div v-else-if="sources.length === 0" class="text-center py-8">
        <p class="text-gray-500">
          No knowledge sources found. Add your first source to get started.
        </p>
        <Button @click="showAddModal = true" class="mt-4"> Add Source </Button>
      </div>

      <div v-else class="space-y-4">
        <div
          v-for="source in sources"
          :key="source.id"
          class="flex items-center justify-between p-4 border rounded-lg"
        >
          <div class="flex items-center">
            <div class="h-10 w-10 rounded-full bg-gray-300 flex items-center justify-center">
              <svg
                class="h-5 w-5 text-gray-600"
                fill="none"
                stroke="currentColor"
                viewBox="0 0 24 24"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                />
              </svg>
            </div>
            <div class="ml-4">
              <p class="text-sm font-medium text-gray-900">{{ source.url }}</p>
              <p class="text-sm text-gray-500">
                {{ source.kind }} • {{ formatDate(source.created_at) }}
              </p>
            </div>
          </div>
          <div class="flex items-center space-x-2">
            <span
              class="inline-flex px-2 py-1 text-xs font-semibold rounded-full"
              :class="
                source.status === 'ready'
                  ? 'bg-green-100 text-green-800'
                  : 'bg-yellow-100 text-yellow-800'
              "
            >
              {{ source.status }}
            </span>
            <Button variant="outline" size="sm" @click="deleteSource(source.id)"> Delete </Button>
          </div>
        </div>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useToast } from 'vue-toastification'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import { formatDate } from '@/lib/utils'
import type { Tenant, KBSource } from '@/types'

interface Props {
  tenant: Tenant
}

const props = defineProps<Props>()
const toast = useToast()

const sources = ref<KBSource[]>([])
const loading = ref(false)
const showAddModal = ref(false)

onMounted(async () => {
  await loadSources()
})

async function loadSources() {
  loading.value = true
  try {
    // TODO: Implement API call
    sources.value = []
  } catch (error) {
    toast.error('Failed to load sources')
  } finally {
    loading.value = false
  }
}

async function deleteSource(sourceId: number) {
  try {
    // TODO: Implement API call
    sources.value = sources.value.filter(s => s.id !== sourceId)
    toast.success('Source deleted successfully')
  } catch (error) {
    toast.error('Failed to delete source')
  }
}
</script>
