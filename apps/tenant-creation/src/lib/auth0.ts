import { createAuth0Client, Auth0Client, User } from '@auth0/auth0-spa-js'

class Auth0Service {
  private client: Auth0Client | null = null
  private isInitialized = false

  async initialize() {
    if (this.isInitialized) return

    this.client = await createAuth0Client({
      domain: (import.meta as any).env?.VITE_AUTH0_DOMAIN || 'dev-k5zxibxw1zo6iimq.us.auth0.com',
      clientId: (import.meta as any).env?.VITE_AUTH0_CLIENT_ID || 'OQJ90E2ZyWurJS7QEvEtJmG5xF2v3w73',
      authorizationParams: {
        redirect_uri: window.location.origin + '/callback',
        audience: (import.meta as any).env?.VITE_AUTH0_AUDIENCE || 'https://dev-k5zxibxw1zo6iimq.us.auth0.com/api/v2/',
        scope: 'openid email profile'
      }
    })

    this.isInitialized = true
  }

  async login() {
    await this.initialize()
    if (!this.client) throw new Error('Auth0 client not initialized')

    await this.client.loginWithRedirect({
      authorizationParams: {
        connection: 'google-oauth2'
      }
    })
  }

  async logout() {
    await this.initialize()
    if (!this.client) throw new Error('Auth0 client not initialized')

    await this.client.logout({
      logoutParams: {
        returnTo: window.location.origin
      }
    })
  }

  async getToken(): Promise<string | null> {
    await this.initialize()
    if (!this.client) return null

    try {
      const token = await this.client.getTokenSilently()
      return token
    } catch (error) {
      console.error('Failed to get token:', error)
      return null
    }
  }

  async getUser(): Promise<User | null> {
    await this.initialize()
    if (!this.client) return null

    try {
      const user = await this.client.getUser()
      return user || null
    } catch (error) {
      console.error('Failed to get user:', error)
      return null
    }
  }

  async isAuthenticated(): Promise<boolean> {
    await this.initialize()
    if (!this.client) return false

    try {
      return await this.client.isAuthenticated()
    } catch (error) {
      console.error('Failed to check authentication:', error)
      return false
    }
  }

  async handleRedirectCallback() {
    await this.initialize()
    if (!this.client) return

    try {
      await this.client.handleRedirectCallback()
    } catch (error) {
      console.error('Failed to handle redirect callback:', error)
    }
  }
}

export const auth0Service = new Auth0Service()
