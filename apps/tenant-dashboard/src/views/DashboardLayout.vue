<template>
  <div class="min-h-screen bg-gray-50">
    <!-- Navigation -->
    <nav class="bg-white shadow-sm border-b border-gray-200">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between h-16">
          <div class="flex">
            <div class="flex-shrink-0 flex items-center">
              <h1 class="text-xl font-semibold text-gray-900">
                AskAway | {{ authStore.tenant?.name || 'Demo Company' }}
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
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1" />
                </svg>
              </button>
            </div>
          </div>
        </div>
      </div>
    </nav>

    <!-- Tabbed Interface -->
    <div class="bg-gradient-to-b from-yellow-200 to-blue-600">
      <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="relative">
          <!-- Tab Container -->
          <div class="flex space-x-0">
            <!-- Dashboard Tab -->
            <router-link
              to="/"
              class="relative z-10 px-6 py-3 text-sm font-medium rounded-t-lg transition-all duration-200"
              :class="{
                'bg-white text-blue-900 border-t-2 border-r-2 border-blue-900 shadow-lg': $route.name === 'DashboardHome',
                'bg-yellow-100 text-blue-800 border-t border-r border-blue-800 hover:bg-yellow-50': $route.name !== 'DashboardHome'
              }"
            >
              <div class="flex items-center space-x-2">
                <div class="w-2 h-2 bg-blue-900 rounded-full"></div>
                <div class="w-8 h-0.5 bg-blue-900"></div>
                <div class="w-2 h-2 bg-blue-900 rounded-full"></div>
              </div>
              <span class="ml-2">Dashboard</span>
            </router-link>

            <!-- Knowledge Base Tab -->
            <router-link
              to="/kb-sources"
              class="relative z-10 px-6 py-3 text-sm font-medium rounded-t-lg transition-all duration-200"
              :class="{
                'bg-white text-blue-900 border-t-2 border-r-2 border-blue-900 shadow-lg': $route.name === 'KBSources',
                'bg-yellow-100 text-blue-800 border-t border-r border-blue-800 hover:bg-yellow-50': $route.name !== 'KBSources'
              }"
            >
              <div class="flex items-center space-x-2">
                <div class="w-6 h-0.5 bg-blue-900"></div>
                <div class="w-2 h-2 bg-blue-900 rounded-full"></div>
              </div>
              <span class="ml-2">Knowledge Base</span>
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
