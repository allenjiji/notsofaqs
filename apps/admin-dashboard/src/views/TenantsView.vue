<template>
  <div>
    <div class="mb-8 flex items-center justify-between">
      <div>
        <h1 class="text-2xl font-bold text-gray-900">Tenants</h1>
        <p class="mt-2 text-sm text-gray-600">Manage all your tenants and their configurations.</p>
      </div>
      <Button @click="showCreateModal = true"> Create Tenant </Button>
    </div>

    <!-- Tenants Table -->
    <Card class="overflow-hidden">
      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading tenants...</p>
      </div>

      <div v-else-if="tenantsStore.tenants.length === 0" class="text-center py-8">
        <p class="text-gray-500">No tenants found. Create your first tenant to get started.</p>
        <Button @click="showCreateModal = true" class="mt-4"> Create Tenant </Button>
      </div>

      <div v-else class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Tenant
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Status
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Conversations
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                KB Sources
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Created
              </th>
              <th
                class="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Actions
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr
              v-for="tenant in tenantsStore.tenants"
              :key="tenant.id"
              class="hover:bg-gray-50 cursor-pointer"
              @click="$router.push(`/tenants/${tenant.id}`)"
            >
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <div class="h-10 w-10 rounded-full bg-gray-300 flex items-center justify-center">
                    <span class="text-sm font-medium text-gray-700">{{
                      tenant.name.charAt(0).toUpperCase()
                    }}</span>
                  </div>
                  <div class="ml-4">
                    <div class="text-sm font-medium text-gray-900">{{ tenant.name }}</div>
                    <div class="text-sm text-gray-500">{{ tenant.slug }}.getaskaway.com</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span
                  class="inline-flex px-2 py-1 text-xs font-semibold rounded-full"
                  :class="
                    tenant.status === 'active'
                      ? 'bg-green-100 text-green-800'
                      : 'bg-gray-100 text-gray-800'
                  "
                >
                  {{ tenant.status || 'active' }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                {{ tenant.conversations_count }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                {{ tenant.kb_sources_count }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                {{ formatDate(tenant.created_at) }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                <button
                  @click.stop="$router.push(`/tenants/${tenant.id}`)"
                  class="text-indigo-600 hover:text-indigo-900"
                >
                  View
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <!-- Pagination -->
      <div
        v-if="tenantsStore.pagination.total_pages > 1"
        class="bg-white px-4 py-3 flex items-center justify-between border-t border-gray-200 sm:px-6"
      >
        <div class="flex-1 flex justify-between sm:hidden">
          <Button
            variant="outline"
            size="sm"
            :disabled="tenantsStore.pagination.current_page === 1"
            @click="loadPage(tenantsStore.pagination.current_page - 1)"
          >
            Previous
          </Button>
          <Button
            variant="outline"
            size="sm"
            :disabled="tenantsStore.pagination.current_page === tenantsStore.pagination.total_pages"
            @click="loadPage(tenantsStore.pagination.current_page + 1)"
          >
            Next
          </Button>
        </div>
        <div class="hidden sm:flex-1 sm:flex sm:items-center sm:justify-between">
          <div>
            <p class="text-sm text-gray-700">
              Showing
              <span class="font-medium">{{
                (tenantsStore.pagination.current_page - 1) * tenantsStore.pagination.per_page + 1
              }}</span>
              to
              <span class="font-medium">{{
                Math.min(
                  tenantsStore.pagination.current_page * tenantsStore.pagination.per_page,
                  tenantsStore.pagination.total_count
                )
              }}</span>
              of
              <span class="font-medium">{{ tenantsStore.pagination.total_count }}</span>
              results
            </p>
          </div>
          <div>
            <nav class="relative z-0 inline-flex rounded-md shadow-sm -space-x-px">
              <Button
                variant="outline"
                size="sm"
                :disabled="tenantsStore.pagination.current_page === 1"
                @click="loadPage(tenantsStore.pagination.current_page - 1)"
              >
                Previous
              </Button>
              <Button
                variant="outline"
                size="sm"
                :disabled="
                  tenantsStore.pagination.current_page === tenantsStore.pagination.total_pages
                "
                @click="loadPage(tenantsStore.pagination.current_page + 1)"
              >
                Next
              </Button>
            </nav>
          </div>
        </div>
      </div>
    </Card>

    <!-- Create Tenant Modal -->
    <div
      v-if="showCreateModal"
      class="fixed inset-0 z-50 overflow-y-auto"
      @click="showCreateModal = false"
    >
      <div class="flex min-h-screen items-center justify-center p-4">
        <div class="relative bg-white rounded-lg shadow-xl max-w-md w-full p-6" @click.stop>
          <h3 class="text-lg font-medium text-gray-900 mb-4">Create New Tenant</h3>

          <form @submit.prevent="handleCreateTenant">
            <div class="space-y-4">
              <div>
                <Label for="name">Tenant Name</Label>
                <Input
                  id="name"
                  v-model="createForm.name"
                  required
                  class="mt-1"
                  placeholder="My Company"
                />
              </div>

              <div>
                <Label for="slug">Subdomain</Label>
                <Input
                  id="slug"
                  v-model="createForm.slug"
                  required
                  class="mt-1"
                  placeholder="mycompany"
                />
                <p class="mt-1 text-sm text-gray-500">
                  This will create: {{ createForm.slug || 'subdomain' }}.getaskaway.com
                </p>
              </div>

              <div v-if="createError" class="text-red-600 text-sm">
                {{ createError }}
              </div>
            </div>

            <div class="mt-6 flex justify-end space-x-3">
              <Button type="button" variant="outline" @click="showCreateModal = false">
                Cancel
              </Button>
              <Button type="submit" :disabled="createLoading">
                {{ createLoading ? 'Creating...' : 'Create Tenant' }}
              </Button>
            </div>
          </form>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useToast } from 'vue-toastification'
import { useTenantsStore } from '@/stores/tenants'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import Input from '@/components/ui/Input.vue'
import Label from '@/components/ui/Label.vue'
import { formatDate } from '@/lib/utils'

const toast = useToast()
const tenantsStore = useTenantsStore()

const loading = ref(false)
const showCreateModal = ref(false)
const createLoading = ref(false)
const createError = ref('')

const createForm = ref({
  name: '',
  slug: '',
})

onMounted(async () => {
  await loadTenants()
})

async function loadTenants(page = 1) {
  loading.value = true
  try {
    await tenantsStore.fetchTenants(page)
  } catch (error) {
    toast.error('Failed to load tenants')
  } finally {
    loading.value = false
  }
}

async function loadPage(page: number) {
  await loadTenants(page)
}

async function handleCreateTenant() {
  createError.value = ''
  createLoading.value = true

  try {
    await tenantsStore.createTenant(createForm.value)
    toast.success('Tenant created successfully!')
    showCreateModal.value = false
    createForm.value = { name: '', slug: '' }
    await loadTenants()
  } catch (error: any) {
    createError.value = error.response?.data?.error || 'Failed to create tenant'
    toast.error(createError.value)
  } finally {
    createLoading.value = false
  }
}
</script>
