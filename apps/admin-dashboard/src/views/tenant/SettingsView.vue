<template>
  <div>
    <div class="mb-8">
      <h2 class="text-xl font-bold text-gray-900">Settings</h2>
      <p class="mt-2 text-sm text-gray-600">
        Configure settings for {{ tenant.name }}.
      </p>
    </div>

    <div class="space-y-6">
      <!-- Basic Settings -->
      <Card class="p-6">
        <h3 class="text-lg font-medium text-gray-900 mb-4">Basic Settings</h3>
        <form @submit.prevent="updateTenant" class="space-y-4">
          <div>
            <Label for="name">Tenant Name</Label>
            <Input
              id="name"
              v-model="form.name"
              required
              class="mt-1"
            />
          </div>

          <div>
            <Label for="primaryColor">Primary Color</Label>
            <div class="mt-1 flex items-center space-x-3">
              <input
                id="primaryColor"
                v-model="form.primary_color"
                type="color"
                class="h-10 w-20 rounded border border-gray-300"
              />
              <Input
                v-model="form.primary_color"
                class="flex-1"
                placeholder="#3B82F6"
              />
            </div>
          </div>

          <div>
            <Label for="status">Status</Label>
            <select
              id="status"
              v-model="form.status"
              class="mt-1 block w-full rounded-md border-gray-300 shadow-sm focus:border-blue-500 focus:ring-blue-500"
            >
              <option value="active">Active</option>
              <option value="inactive">Inactive</option>
              <option value="suspended">Suspended</option>
            </select>
          </div>

          <div class="flex justify-end">
            <Button type="submit" :disabled="saving">
              {{ saving ? 'Saving...' : 'Save Changes' }}
            </Button>
          </div>
        </form>
      </Card>

      <!-- API Keys -->
      <Card class="p-6">
        <h3 class="text-lg font-medium text-gray-900 mb-4">API Keys</h3>
        <div v-if="apiKeys.length === 0" class="text-center py-4">
          <p class="text-gray-500">No API keys found.</p>
          <Button @click="createApiKey" class="mt-2" :disabled="creatingKey">
            {{ creatingKey ? 'Creating...' : 'Create API Key' }}
          </Button>
        </div>
        <div v-else class="space-y-4">
          <div
            v-for="key in apiKeys"
            :key="key.id"
            class="flex items-center justify-between p-4 border rounded-lg"
          >
            <div>
              <p class="text-sm font-medium text-gray-900">{{ key.public_key }}</p>
              <p class="text-sm text-gray-500">
                Created {{ formatDate(key.created_at) }}
                <span v-if="key.last_used_at">• Last used {{ formatDate(key.last_used_at) }}</span>
              </p>
            </div>
            <div class="flex items-center space-x-2">
              <span
                class="inline-flex px-2 py-1 text-xs font-semibold rounded-full"
                :class="key.status === 'active' ? 'bg-green-100 text-green-800' : 'bg-gray-100 text-gray-800'"
              >
                {{ key.status }}
              </span>
              <Button variant="outline" size="sm" @click="regenerateKey(key.id)">
                Regenerate
              </Button>
              <Button variant="outline" size="sm" @click="revokeKey(key.id)">
                Revoke
              </Button>
            </div>
          </div>
          <Button @click="createApiKey" :disabled="creatingKey">
            {{ creatingKey ? 'Creating...' : 'Create New API Key' }}
          </Button>
        </div>
      </Card>

      <!-- Danger Zone -->
      <Card class="p-6 border-red-200">
        <h3 class="text-lg font-medium text-red-900 mb-4">Danger Zone</h3>
        <div class="space-y-4">
          <div>
            <h4 class="text-sm font-medium text-gray-900">Delete Tenant</h4>
            <p class="text-sm text-gray-500">
              Permanently delete this tenant and all associated data. This action cannot be undone.
            </p>
            <Button
              variant="destructive"
              class="mt-2"
              @click="showDeleteModal = true"
            >
              Delete Tenant
            </Button>
          </div>
        </div>
      </Card>
    </div>

    <!-- Delete Confirmation Modal -->
    <div
      v-if="showDeleteModal"
      class="fixed inset-0 z-50 overflow-y-auto"
      @click="showDeleteModal = false"
    >
      <div class="flex min-h-screen items-center justify-center p-4">
        <div
          class="relative bg-white rounded-lg shadow-xl max-w-md w-full p-6"
          @click.stop
        >
          <h3 class="text-lg font-medium text-gray-900 mb-4">Delete Tenant</h3>
          <p class="text-sm text-gray-600 mb-6">
            Are you sure you want to delete "{{ tenant.name }}"? This action cannot be undone.
          </p>
          <div class="flex justify-end space-x-3">
            <Button variant="outline" @click="showDeleteModal = false">
              Cancel
            </Button>
            <Button variant="destructive" @click="deleteTenant" :disabled="deleting">
              {{ deleting ? 'Deleting...' : 'Delete' }}
            </Button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'vue-toastification'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import Input from '@/components/ui/Input.vue'
import Label from '@/components/ui/Label.vue'
import { formatDate } from '@/lib/utils'
import type { Tenant, ApiKey } from '@/types'

interface Props {
  tenant: Tenant
}

const props = defineProps<Props>()
const router = useRouter()
const toast = useToast()

const form = ref({
  name: props.tenant.name,
  primary_color: props.tenant.primary_color || '#3B82F6',
  status: props.tenant.status || 'active'
})

const apiKeys = ref<ApiKey[]>([])
const saving = ref(false)
const creatingKey = ref(false)
const deleting = ref(false)
const showDeleteModal = ref(false)

onMounted(async () => {
  await loadApiKeys()
})

async function loadApiKeys() {
  try {
    // TODO: Implement API call
    apiKeys.value = []
  } catch (error) {
    console.error('Error loading API keys:', error)
  }
}

async function updateTenant() {
  saving.value = true
  try {
    // TODO: Implement API call
    toast.success('Settings updated successfully')
  } catch (error) {
    toast.error('Failed to update settings')
  } finally {
    saving.value = false
  }
}

async function createApiKey() {
  creatingKey.value = true
  try {
    // TODO: Implement API call
    toast.success('API key created successfully')
    await loadApiKeys()
  } catch (error) {
    toast.error('Failed to create API key')
  } finally {
    creatingKey.value = false
  }
}

async function regenerateKey(keyId: number) {
  try {
    // TODO: Implement API call
    toast.success('API key regenerated successfully')
    await loadApiKeys()
  } catch (error) {
    toast.error('Failed to regenerate API key')
  }
}

async function revokeKey(keyId: number) {
  try {
    // TODO: Implement API call
    toast.success('API key revoked successfully')
    await loadApiKeys()
  } catch (error) {
    toast.error('Failed to revoke API key')
  }
}

async function deleteTenant() {
  deleting.value = true
  try {
    // TODO: Implement API call
    toast.success('Tenant deleted successfully')
    router.push('/tenants')
  } catch (error) {
    toast.error('Failed to delete tenant')
  } finally {
    deleting.value = false
    showDeleteModal.value = false
  }
}
</script>
