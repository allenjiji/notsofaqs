<template>
  <div>
    <div class="mb-8">
      <h2 class="text-xl font-bold text-gray-900">Analytics</h2>
      <p class="mt-2 text-sm text-gray-600">View analytics and insights for {{ tenant.name }}.</p>
    </div>

    <Card class="p-6">
      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading analytics...</p>
      </div>

      <div v-else class="space-y-6">
        <!-- Overview Stats -->
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <div class="bg-blue-50 p-4 rounded-lg">
            <p class="text-sm font-medium text-blue-600">Total Conversations</p>
            <p class="text-2xl font-bold text-blue-900">
              {{ analytics.overview.total_conversations }}
            </p>
          </div>
          <div class="bg-green-50 p-4 rounded-lg">
            <p class="text-sm font-medium text-green-600">Total QNAs</p>
            <p class="text-2xl font-bold text-green-900">{{ analytics.overview.total_messages }}</p>
          </div>
          <div class="bg-yellow-50 p-4 rounded-lg">
            <p class="text-sm font-medium text-yellow-600">Active Sources</p>
            <p class="text-2xl font-bold text-yellow-900">
              {{ analytics.overview.active_sources }}
            </p>
          </div>
          <div class="bg-purple-50 p-4 rounded-lg">
            <p class="text-sm font-medium text-purple-600">Avg Messages/Conv</p>
            <p class="text-2xl font-bold text-purple-900">
              {{ analytics.overview.avg_messages_per_conversation }}
            </p>
          </div>
        </div>

        <!-- Top Questions -->
        <div v-if="analytics.top_questions.length > 0">
          <h3 class="text-lg font-medium text-gray-900 mb-4">Top Questions</h3>
          <div class="space-y-2">
            <div
              v-for="(question, index) in analytics.top_questions"
              :key="index"
              class="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
            >
              <p class="text-sm text-gray-900">{{ question.question }}</p>
              <span class="text-sm font-medium text-gray-600">{{ question.count }} times</span>
            </div>
          </div>
        </div>

        <!-- Sources Performance -->
        <div v-if="analytics.sources.length > 0">
          <h3 class="text-lg font-medium text-gray-900 mb-4">Source Performance</h3>
          <div class="space-y-2">
            <div
              v-for="source in analytics.sources"
              :key="source.id"
              class="flex items-center justify-between p-3 bg-gray-50 rounded-lg"
            >
              <div>
                <p class="text-sm font-medium text-gray-900">{{ source.url }}</p>
                <p class="text-sm text-gray-500">{{ source.kind }} • {{ source.status }}</p>
              </div>
              <span class="text-sm font-medium text-gray-600"
                >{{ source.conversations_count }} conversations</span
              >
            </div>
          </div>
        </div>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import Card from '@/components/ui/Card.vue'
import type { Tenant, AnalyticsData } from '@/types'

interface Props {
  tenant: Tenant
}

const props = defineProps<Props>()

const analytics = ref<AnalyticsData>({
  overview: {
    total_conversations: 0,
    total_messages: 0,
    active_sources: 0,
    avg_messages_per_conversation: 0,
  },
  conversations: {
    total: 0,
    by_source: {},
    by_day: {},
  },
  messages: {
    total: 0,
    by_role: {},
    by_day: {},
  },
  top_questions: [],
  sources: [],
  daily_activity: {},
})

const loading = ref(false)

onMounted(async () => {
  await loadAnalytics()
})

async function loadAnalytics() {
  loading.value = true
  try {
    // TODO: Implement API call
    // const data = await api.getAnalytics(props.tenant.id)
    // analytics.value = data
  } catch (error) {
    console.error('Error loading analytics:', error)
  } finally {
    loading.value = false
  }
}
</script>
