import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/login',
      name: 'Login',
      component: () => import('@/views/LoginView.vue'),
      meta: { requiresGuest: true }
    },
    {
      path: '/callback',
      name: 'AuthCallback',
      component: () => import('@/views/AuthCallbackView.vue')
    },
    {
      path: '/',
      name: 'Dashboard',
      component: () => import('@/views/DashboardLayout.vue'),
      meta: { requiresAuth: true },
      children: [
        {
          path: '',
          name: 'DashboardHome',
          component: () => import('@/views/DashboardView.vue')
        },
        {
          path: 'kb-sources',
          name: 'KBSources',
          component: () => import('@/views/KBSourcesView.vue')
        },
        {
          path: 'kb-sources/add',
          name: 'AddKBSource',
          component: () => import('@/views/AddKBSourceView.vue')
        },
        {
          path: 'widget-config',
          name: 'WidgetConfig',
          component: () => import('@/views/WidgetConfigView.vue')
        },
        {
          path: 'onboarding',
          name: 'Onboarding',
          component: () => import('@/views/OnboardingView.vue')
        }
      ]
    },
    {
      path: '/manage',
      name: 'ManageDashboard',
      component: () => import('@/views/DashboardLayout.vue'),
      meta: { requiresAuth: true },
      children: [
        {
          path: '',
          name: 'ManageDashboardHome',
          component: () => import('@/views/DashboardView.vue')
        },
        {
          path: 'kb-sources',
          name: 'ManageKBSources',
          component: () => import('@/views/KBSourcesView.vue')
        },
        {
          path: 'kb-sources/add',
          name: 'ManageAddKBSource',
          component: () => import('@/views/AddKBSourceView.vue')
        },
        {
          path: 'widget-config',
          name: 'ManageWidgetConfig',
          component: () => import('@/views/WidgetConfigView.vue')
        },
        {
          path: 'onboarding',
          name: 'ManageOnboarding',
          component: () => import('@/views/OnboardingView.vue')
        }
      ]
    }
  ]
})

// Navigation guard
router.beforeEach(async (to, from, next) => {
  const authStore = useAuthStore()

  // Check if user is authenticated
  const isAuthenticated = await authStore.checkAuth()

  if (to.meta.requiresAuth && !isAuthenticated) {
    next('/login')
  } else if (to.meta.requiresGuest && isAuthenticated) {
    next('/')
  } else {
    next()
  }
})

export default router
