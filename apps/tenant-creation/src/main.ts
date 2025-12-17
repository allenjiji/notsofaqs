import { createApp } from 'vue'
import { createPinia } from 'pinia'
import { createRouter, createWebHistory } from 'vue-router'
import App from './App.vue'
import './style.css'
import { auth0Service } from './lib/auth0'

// Import views
import TenantCreationView from './views/TenantCreationView.vue'
import CallbackView from './views/CallbackView.vue'

// Create router
const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/create-app',
      name: 'tenant-creation',
      component: TenantCreationView,
    },
    {
      path: '/callback',
      name: 'callback',
      component: CallbackView,
    },
  ],
})

// Create app
const app = createApp(App)
app.use(createPinia())
app.use(router)

// Mount the app
app.mount('#app')
