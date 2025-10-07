import { createRouter, createWebHistory } from 'vue-router'

const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/c/:tenant?',
      name: 'chat',
      component: () => import('@/views/ChatView.vue'),
      props: route => ({
        tenant: route.params.tenant || 'demo',
      }),
    },
    {
      path: '/',
      redirect: '/c/demo',
    },
  ],
})

export default router
