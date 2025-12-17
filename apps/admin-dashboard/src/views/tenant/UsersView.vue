<template>
  <div>
    <div class="mb-6">
      <h2 class="text-lg font-medium text-gray-900">Users</h2>
      <p class="mt-1 text-sm text-gray-600">Manage users for {{ tenant.name }}</p>
    </div>

    <!-- Users Table -->
    <Card class="overflow-hidden">
      <div v-if="loading" class="text-center py-8">
        <div
          class="inline-block animate-spin rounded-full h-8 w-8 border-b-2 border-gray-900"
        ></div>
        <p class="mt-2 text-sm text-gray-500">Loading users...</p>
      </div>

      <div v-else-if="users.length === 0" class="text-center py-8">
        <p class="text-gray-500">No users found for this tenant.</p>
      </div>

      <div v-else class="overflow-x-auto">
        <table class="min-w-full divide-y divide-gray-200">
          <thead class="bg-gray-50">
            <tr>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                User
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Role
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Status
              </th>
              <th
                class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Last Login
              </th>
              <th
                class="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider"
              >
                Actions
              </th>
            </tr>
          </thead>
          <tbody class="bg-white divide-y divide-gray-200">
            <tr v-for="user in users" :key="user.id" class="hover:bg-gray-50">
              <td class="px-6 py-4 whitespace-nowrap">
                <div class="flex items-center">
                  <div class="h-10 w-10 rounded-full bg-gray-300 flex items-center justify-center">
                    <span class="text-sm font-medium text-gray-700">
                      {{ user.first_name?.charAt(0) || user.email?.charAt(0) }}
                    </span>
                  </div>
                  <div class="ml-4">
                    <div class="text-sm font-medium text-gray-900">
                      {{ user.first_name }} {{ user.last_name }}
                    </div>
                    <div class="text-sm text-gray-500">{{ user.email }}</div>
                  </div>
                </div>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span
                  class="inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-blue-100 text-blue-800"
                >
                  {{ user.role }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap">
                <span
                  class="inline-flex px-2 py-1 text-xs font-semibold rounded-full"
                  :class="user.active ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800'"
                >
                  {{ user.active ? 'Active' : 'Inactive' }}
                </span>
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-500">
                {{ formatDate(user.last_login_at) }}
              </td>
              <td class="px-6 py-4 whitespace-nowrap text-right text-sm font-medium">
                <button
                  @click="toggleUserStatus(user)"
                  class="text-indigo-600 hover:text-indigo-900 mr-3"
                >
                  {{ user.active ? 'Deactivate' : 'Activate' }}
                </button>
                <button @click="viewUserDetails(user)" class="text-gray-600 hover:text-gray-900">
                  View Details
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </Card>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useToast } from 'vue-toastification'
import Card from '@/components/ui/Card.vue'
import type { Tenant, User } from '@/types'

interface Props {
  tenant: Tenant
}

const props = defineProps<Props>()
const toast = useToast()

const users = ref<User[]>([])
const loading = ref(false)

onMounted(async () => {
  await loadUsers()
})

async function loadUsers() {
  loading.value = true
  try {
    // Mock data for now - replace with actual API call
    users.value = [
      {
        id: 1,
        email: 'admin@demo.com',
        first_name: 'Demo',
        last_name: 'User',
        full_name: 'Demo User',
        role: 'tenant_user',
        active: true,
        last_login_at: new Date().toISOString(),
        created_at: new Date().toISOString(),
        tenant_id: props.tenant.id,
      },
      {
        id: 2,
        email: 'support@demo.com',
        first_name: 'Support',
        last_name: 'Agent',
        full_name: 'Support Agent',
        role: 'tenant_user',
        active: true,
        last_login_at: new Date(Date.now() - 86400000).toISOString(),
        created_at: new Date().toISOString(),
        tenant_id: props.tenant.id,
      },
    ]
  } catch (error) {
    toast.error('Failed to load users')
  } finally {
    loading.value = false
  }
}

function formatDate(dateString: string | undefined): string {
  if (!dateString) return 'Never'
  const date = new Date(dateString)
  return (
    date.toLocaleDateString() +
    ' ' +
    date.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })
  )
}

async function toggleUserStatus(user: User) {
  try {
    // Mock API call - replace with actual implementation
    user.active = !user.active
    toast.success(`User ${user.active ? 'activated' : 'deactivated'} successfully`)
  } catch (error) {
    toast.error('Failed to update user status')
  }
}

function viewUserDetails(user: User) {
  // Navigate to user details or show modal
  console.log('View user details:', user)
}
</script>
