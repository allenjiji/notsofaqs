<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Navigation -->
    <nav class="bg-white shadow-sm border-b border-gray-200">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between h-16">
          <div class="flex">
            <div class="flex-shrink-0 flex items-center">
              <h1 class="text-xl font-semibold text-gray-900">
                NotSoFAQs | {{ authStore.tenant?.name || 'Demo Company' }}
              </h1>
            </div>
          </div>
          <div class="flex items-center">
            <div class="flex-shrink-0">
              <span class="text-sm text-gray-500">
                {{ authStore.user?.full_name }}
              </span>
            </div>
            <div class="ml-3">
              <button
                @click="handleLogout"
                class="bg-white p-1 rounded-full text-gray-400 hover:text-gray-500 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-blue-500"
              >
                <span class="sr-only">Logout</span>
                <svg class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    stroke-width="2"
                    d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"
                  />
                </svg>
              </button>
            </div>
          </div>
        </div>
      </div>
    </nav>

    <!-- Tabbed Interface -->
    <div class="bg-white border-b border-gray-200">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="relative">
          <!-- Tab Container -->
          <div class="flex space-x-0">
            <!-- Dashboard Tab -->
            <router-link
              to="/manage"
              class="relative z-10 px-6 py-3 text-sm font-medium border-b-2 transition-colors duration-200"
              :class="{
                'border-blue-500 text-blue-600': $route.name === 'ManageDashboardHome',
                'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300':
                  $route.name !== 'ManageDashboardHome',
              }"
            >
              Dashboard
            </router-link>

            <!-- Knowledge Base Tab -->
            <router-link
              to="/manage/kb-sources"
              class="relative z-10 px-6 py-3 text-sm font-medium border-b-2 transition-colors duration-200"
              :class="{
                'border-blue-500 text-blue-600': $route.name === 'ManageKBSources',
                'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300':
                  $route.name !== 'ManageKBSources',
              }"
            >
              Knowledge Base
            </router-link>

            <!-- Sessions Tab -->
            <router-link
              to="/manage/sessions"
              class="relative z-10 px-6 py-3 text-sm font-medium border-b-2 transition-colors duration-200"
              :class="{
                'border-blue-500 text-blue-600': $route.name === 'ManageSessions',
                'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300':
                  $route.name !== 'ManageSessions',
              }"
            >
              Sessions
            </router-link>
          </div>
        </div>
      </div>
    </div>

    <!-- Main content -->
    <main class="max-w-7xl mx-auto py-6 sm:px-6 lg:px-8">
      <div class="bg-white rounded-lg shadow-sm border border-gray-200 min-h-96">
        <router-view />
      </div>
    </main>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = useRouter()
const authStore = useAuthStore()

async function handleLogout() {
  await authStore.logout()
  router.push('/login')
}
</script>
