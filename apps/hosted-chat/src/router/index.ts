import { createRouter, createWebHistory } from 'vue-router'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/',
      name: 'chat',
      component: () => import('@/views/ChatView.vue'),
      props: () => ({
        tenant: 'demo', // Will be determined from subdomain
      }),
    },
    {
      path: '/ask',
      name: 'ask',
      component: () => import('@/views/ChatView.vue'),
      props: () => ({
        tenant: 'demo', // Will be determined from subdomain
      }),
    },
  ],
})

export default router
