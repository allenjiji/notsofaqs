import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/login',
      name: 'Login',
      component: () => import('@/views/LoginView.vue'),
      meta: { requiresGuest: true },
    },
    {
      path: '/callback',
      name: 'AuthCallback',
      component: () => import('@/views/AuthCallbackView.vue'),
    },
    {
      path: '/onboarding',
      name: 'Onboarding',
      component: () => import('@/views/OnboardingView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/',
      component: () => import('@/views/DashboardLayout.vue'),
      meta: { requiresAuth: true },
      children: [
        {
          path: '',
          name: 'Dashboard',
          component: () => import('@/views/DashboardView.vue'),
        },
        {
          path: 'tenants',
          name: 'Tenants',
          component: () => import('@/views/TenantsView.vue'),
        },
        {
          path: 'tenants/:id',
          name: 'TenantDetail',
          component: () => import('@/views/TenantDetailView.vue'),
          children: [
            {
              path: '',
              name: 'TenantOverview',
              component: () => import('@/views/tenant/OverviewView.vue'),
            },
            {
              path: 'kb-sources',
              name: 'TenantKBSources',
              component: () => import('@/views/tenant/KBSourcesView.vue'),
            },
            {
              path: 'conversations',
              name: 'TenantConversations',
              component: () => import('@/views/tenant/ConversationsView.vue'),
            },
            {
              path: 'analytics',
              name: 'TenantAnalytics',
              component: () => import('@/views/tenant/AnalyticsView.vue'),
            },
            {
              path: 'settings',
              name: 'TenantSettings',
              component: () => import('@/views/tenant/SettingsView.vue'),
            },
          ],
        },
      ],
    },
  ],
})

router.beforeEach((to, from, next) => {
  const authStore = useAuthStore()

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    next('/login')
  } else if (to.meta.requiresGuest && authStore.isAuthenticated) {
    next('/')
  } else {
    next()
  }
})

export default router
