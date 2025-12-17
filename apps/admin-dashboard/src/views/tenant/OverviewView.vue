<template>
  <div>
    <!-- Stats Grid -->
    <div class="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4 mb-8">
      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-blue-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">Total Conversations</p>
            <p class="text-2xl font-semibold text-gray-900">{{ tenant.conversations_count }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-green-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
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
            <p class="text-sm font-medium text-gray-500">KB Sources</p>
            <p class="text-2xl font-semibold text-gray-900">{{ tenant.kb_sources_count }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-yellow-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M15 7a2 2 0 012 2m4 0a6 6 0 01-7.743 5.743L11 17H9v2H7v2H4a1 1 0 01-1-1v-2.586a1 1 0 01.293-.707l5.964-5.964A6 6 0 1121 9z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">API Keys</p>
            <p class="text-2xl font-semibold text-gray-900">{{ tenant.api_keys_count }}</p>
          </div>
        </div>
      </Card>

      <Card class="p-6">
        <div class="flex items-center">
          <div class="flex-shrink-0">
            <div class="h-8 w-8 rounded-md bg-purple-500 flex items-center justify-center">
              <svg class="h-5 w-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M13 10V3L4 14h7v7l9-11h-7z"
                />
              </svg>
            </div>
          </div>
          <div class="ml-4">
            <p class="text-sm font-medium text-gray-500">Status</p>
            <p class="text-2xl font-semibold text-gray-900 capitalize">
              {{ tenant.status || 'Active' }}
            </p>
          </div>
        </div>
      </Card>
    </div>

    <!-- Tenant Info -->
    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
      <Card class="p-6">
        <h3 class="text-lg font-medium text-gray-900 mb-4">Tenant Information</h3>
        <dl class="space-y-3">
          <div>
            <dt class="text-sm font-medium text-gray-500">Name</dt>
            <dd class="text-sm text-gray-900">{{ tenant.name }}</dd>
          </div>
          <div>
            <dt class="text-sm font-medium text-gray-500">Slug</dt>
            <dd class="text-sm text-gray-900">{{ tenant.slug }}</dd>
          </div>
          <div>
            <dt class="text-sm font-medium text-gray-500">Domain</dt>
            <dd class="text-sm text-gray-900">{{ tenant.slug }}.morethanfaqs.com</dd>
          </div>
          <div>
            <dt class="text-sm font-medium text-gray-500">Created</dt>
            <dd class="text-sm text-gray-900">{{ formatDate(tenant.created_at) }}</dd>
          </div>
          <div>
            <dt class="text-sm font-medium text-gray-500">Last Updated</dt>
            <dd class="text-sm text-gray-900">{{ formatDate(tenant.updated_at) }}</dd>
          </div>
        </dl>
      </Card>

      <Card class="p-6">
        <h3 class="text-lg font-medium text-gray-900 mb-4">Widget Configuration</h3>
        <dl class="space-y-3">
          <div>
            <dt class="text-sm font-medium text-gray-500">Primary Color</dt>
            <dd class="flex items-center space-x-2">
              <div
                class="w-6 h-6 rounded border border-gray-300"
                :style="{ backgroundColor: tenant.primary_color || '#3B82F6' }"
              ></div>
              <span class="text-sm text-gray-900">{{ tenant.primary_color || '#3B82F6' }}</span>
            </dd>
          </div>
          <div>
            <dt class="text-sm font-medium text-gray-500">Widget URL</dt>
            <dd class="text-sm text-gray-900 break-all">
              <a
                :href="`https://${tenant.slug}.morethanfaqs.com`"
                target="_blank"
                class="text-blue-600 hover:text-blue-800"
              >
                {{ tenant.slug }}.morethanfaqs.com
              </a>
            </dd>
          </div>
        </dl>

        <div class="mt-4">
          <Button
            @click="$router.push(`/tenants/${tenant.id}/settings`)"
            variant="outline"
            size="sm"
          >
            Configure Widget
          </Button>
        </div>
      </Card>
    </div>

    <!-- Quick Actions -->
    <Card class="p-6 mt-6">
      <h3 class="text-lg font-medium text-gray-900 mb-4">Quick Actions</h3>
      <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <Button @click="$router.push(`/tenants/${tenant.id}/kb-sources`)" variant="outline">
          Manage KB Sources
        </Button>
        <Button @click="$router.push(`/tenants/${tenant.id}/conversations`)" variant="outline">
          View Conversations
        </Button>
        <Button @click="$router.push(`/tenants/${tenant.id}/analytics`)" variant="outline">
          View Analytics
        </Button>
        <Button @click="$router.push(`/tenants/${tenant.id}/settings`)" variant="outline">
          Settings
        </Button>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import { formatDate } from '@/lib/utils'
import type { Tenant } from '@/types'

interface Props {
  tenant: Tenant
}

defineProps<Props>()
</script>
