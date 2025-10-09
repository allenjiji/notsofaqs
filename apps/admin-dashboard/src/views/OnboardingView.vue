<template>
  <div class="min-h-screen bg-gray-50 py-12 px-4 sm:px-6 lg:px-8">
    <div class="max-w-3xl mx-auto">
      <!-- Progress Steps -->
      <div class="mb-8">
        <div class="flex items-center justify-between">
          <div
            v-for="(step, index) in steps"
            :key="index"
            class="flex items-center"
          >
            <div
              class="flex items-center justify-center w-8 h-8 rounded-full text-sm font-medium"
              :class="currentStep > index ? 'bg-blue-600 text-white' : currentStep === index ? 'bg-blue-600 text-white' : 'bg-gray-200 text-gray-600'"
            >
              {{ index + 1 }}
            </div>
            <div class="ml-2 text-sm font-medium text-gray-900">{{ step.title }}</div>
            <div
              v-if="index < steps.length - 1"
              class="ml-4 w-16 h-0.5"
              :class="currentStep > index ? 'bg-blue-600' : 'bg-gray-200'"
            ></div>
          </div>
        </div>
      </div>

      <!-- Step Content -->
      <Card class="p-8">
        <!-- Step 1: Account Setup -->
        <div v-if="currentStep === 0">
          <h2 class="text-2xl font-bold text-gray-900 mb-6">Account Setup</h2>
          <p class="text-gray-600 mb-6">Let's set up your tenant account with a unique subdomain.</p>

          <form @submit.prevent="nextStep" class="space-y-6">
            <div>
              <Label for="tenantName">Tenant Name</Label>
              <Input
                id="tenantName"
                v-model="form.name"
                required
                class="mt-1"
                placeholder="My Company"
              />
            </div>

            <div>
              <Label for="tenantSlug">Subdomain Slug</Label>
              <Input
                id="tenantSlug"
                v-model="form.slug"
                required
                class="mt-1"
                placeholder="mycompany"
                @input="checkSlugAvailability"
              />
              <p class="mt-1 text-sm text-gray-500">
                This will create: {{ form.slug || 'slug' }}.morethanfaqs.com
              </p>
              <div v-if="slugCheck.loading" class="mt-1 text-sm text-blue-600">
                Checking availability...
              </div>
              <div v-else-if="slugCheck.available === false" class="mt-1 text-sm text-red-600">
                This slug is not available
              </div>
              <div v-else-if="slugCheck.available === true" class="mt-1 text-sm text-green-600">
                ✓ Available
              </div>
            </div>

            <div>
              <Label for="email">Contact Email</Label>
              <Input
                id="email"
                v-model="form.email"
                type="email"
                required
                class="mt-1"
                placeholder="admin@mycompany.com"
              />
            </div>
          </form>
        </div>

        <!-- Step 2: Branding -->
        <div v-if="currentStep === 1">
          <h2 class="text-2xl font-bold text-gray-900 mb-6">Branding & Preferences</h2>
          <p class="text-gray-600 mb-6">Customize your widget appearance and behavior.</p>

          <div class="space-y-6">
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
              <Label for="bubbleText">Widget Button Text</Label>
              <Input
                id="bubbleText"
                v-model="form.bubble_text"
                class="mt-1"
                placeholder="Ask AI"
              />
            </div>

            <div>
              <Label>Widget Position</Label>
              <div class="mt-2 space-y-2">
                <label class="flex items-center">
                  <input
                    v-model="form.position"
                    type="radio"
                    value="modal"
                    class="mr-2"
                  />
                  Modal (Center Screen)
                </label>
                <label class="flex items-center">
                  <input
                    v-model="form.position"
                    type="radio"
                    value="inline"
                    class="mr-2"
                  />
                  Inline (Embedded)
                </label>
              </div>
            </div>
          </div>
        </div>

        <!-- Step 3: Knowledge Base -->
        <div v-if="currentStep === 2">
          <h2 class="text-2xl font-bold text-gray-900 mb-6">Knowledge Base</h2>
          <p class="text-gray-600 mb-6">Add your first knowledge source to get started.</p>

          <div class="space-y-6">
            <div>
              <Label for="kbUrl">Website URL</Label>
              <Input
                id="kbUrl"
                v-model="form.kb_url"
                type="url"
                class="mt-1"
                placeholder="https://mycompany.com/docs"
              />
              <p class="mt-1 text-sm text-gray-500">
                We'll crawl this URL to build your knowledge base
              </p>
            </div>

            <div class="text-center">
              <p class="text-sm text-gray-500">or</p>
            </div>

            <div>
              <Label>Skip for now</Label>
              <p class="mt-1 text-sm text-gray-500">
                You can add knowledge sources later from your dashboard
              </p>
            </div>
          </div>
        </div>

        <!-- Step 4: Widget Installation -->
        <div v-if="currentStep === 3">
          <h2 class="text-2xl font-bold text-gray-900 mb-6">Widget Installation</h2>
          <p class="text-gray-600 mb-6">Copy this code to your website to enable the AI chat widget.</p>

          <div class="space-y-6">
            <div>
              <Label>Your API Key</Label>
              <div class="mt-1 flex items-center space-x-2">
                <Input
                  :value="apiKey"
                  readonly
                  class="flex-1"
                />
                <Button
                  type="button"
                  variant="outline"
                  @click="copyToClipboard(apiKey)"
                >
                  Copy
                </Button>
              </div>
            </div>

            <div>
              <Label>Widget Installation Code</Label>
              <div class="mt-1">
                <pre class="bg-gray-100 p-4 rounded-md text-sm overflow-x-auto"><code>{{ widgetCode }}</code></pre>
                <Button
                  type="button"
                  variant="outline"
                  class="mt-2"
                  @click="copyToClipboard(widgetCode)"
                >
                  Copy Code
                </Button>
              </div>
            </div>

            <div class="bg-blue-50 p-4 rounded-md">
              <h4 class="font-medium text-blue-900">Preview</h4>
              <p class="text-sm text-blue-700 mt-1">
                Your widget will be available at: <strong>{{ form.slug }}.morethanfaqs.com</strong>
              </p>
            </div>
          </div>
        </div>

        <!-- Step 5: Success -->
        <div v-if="currentStep === 4">
          <div class="text-center">
            <div class="mx-auto flex items-center justify-center h-12 w-12 rounded-full bg-green-100">
              <svg class="h-6 w-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7" />
              </svg>
            </div>
            <h2 class="mt-4 text-2xl font-bold text-gray-900">Setup Complete!</h2>
            <p class="mt-2 text-gray-600">
              Your tenant has been created successfully. You can now start using your AI chat widget.
            </p>

            <div class="mt-6 space-y-4">
              <div class="bg-gray-50 p-4 rounded-md">
                <h4 class="font-medium text-gray-900">Your Tenant URL</h4>
                <p class="text-sm text-gray-600 mt-1">{{ form.slug }}.morethanfaqs.com</p>
              </div>

              <div class="flex justify-center space-x-4">
                <Button @click="$router.push('/')">
                  Go to Dashboard
                </Button>
                <Button variant="outline" @click="$router.push(`/tenants/${createdTenantId}`)">
                  View Tenant Details
                </Button>
              </div>
            </div>
          </div>
        </div>

        <!-- Navigation Buttons -->
        <div v-if="currentStep < 4" class="mt-8 flex justify-between">
          <Button
            v-if="currentStep > 0"
            variant="outline"
            @click="prevStep"
          >
            Previous
          </Button>
          <div v-else></div>

          <Button
            @click="currentStep === 3 ? createTenant() : nextStep()"
            :disabled="!canProceed"
          >
            {{ currentStep === 3 ? 'Create Tenant' : 'Next' }}
          </Button>
        </div>
      </Card>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch } from 'vue'
import { useRouter } from 'vue-router'
import { useToast } from 'vue-toastification'
import { useTenantsStore } from '@/stores/tenants'
import Button from '@/components/ui/Button.vue'
import Card from '@/components/ui/Card.vue'
import Input from '@/components/ui/Input.vue'
import Label from '@/components/ui/Label.vue'
import { copyToClipboard, generateWidgetCode, validateSlug } from '@/lib/utils'

const router = useRouter()
const toast = useToast()
const tenantsStore = useTenantsStore()

const currentStep = ref(0)
const createdTenantId = ref<number | null>(null)

const steps = [
  { title: 'Account Setup' },
  { title: 'Branding' },
  { title: 'Knowledge Base' },
  { title: 'Widget Code' },
  { title: 'Complete' }
]

const form = ref({
  name: '',
  slug: '',
  email: '',
  primary_color: '#3B82F6',
  bubble_text: 'Ask AI',
  position: 'modal',
  kb_url: ''
})

const slugCheck = ref({
  loading: false,
  available: null as boolean | null
})

const apiKey = ref('pub_' + Math.random().toString(36).substr(2, 9))

const widgetCode = computed(() => {
  return generateWidgetCode(form.value.slug, apiKey.value, form.value.position as 'modal' | 'inline')
})

const canProceed = computed(() => {
  switch (currentStep.value) {
    case 0:
      return form.value.name && form.value.slug && form.value.email && slugCheck.value.available === true
    case 1:
      return true
    case 2:
      return true
    case 3:
      return true
    default:
      return false
  }
})

watch(() => form.value.slug, () => {
  if (form.value.slug) {
    const validation = validateSlug(form.value.slug)
    if (!validation.valid) {
      slugCheck.value.available = false
      return
    }
    checkSlugAvailability()
  }
})

async function checkSlugAvailability() {
  if (!form.value.slug) return

  slugCheck.value.loading = true
  try {
    const available = await tenantsStore.validateSlug(form.value.slug)
    slugCheck.value.available = available
  } catch (error) {
    slugCheck.value.available = false
  } finally {
    slugCheck.value.loading = false
  }
}

function nextStep() {
  if (currentStep.value < steps.length - 1) {
    currentStep.value++
  }
}

function prevStep() {
  if (currentStep.value > 0) {
    currentStep.value--
  }
}

async function createTenant() {
  try {
    const tenant = await tenantsStore.createTenant({
      name: form.value.name,
      slug: form.value.slug,
      primary_color: form.value.primary_color,
      status: 'active'
    })

    createdTenantId.value = tenant.id
    currentStep.value = 4

    toast.success('Tenant created successfully!')
  } catch (error: any) {
    toast.error(error.response?.data?.error || 'Failed to create tenant')
  }
}
</script>
