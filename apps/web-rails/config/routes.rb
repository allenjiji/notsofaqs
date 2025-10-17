Rails.application.routes.draw do
  # Frontend serving routes based on subdomain and path

  # Admin subdomain routes - serve admin dashboard
  constraints subdomain: 'admin' do
    get '*path', to: 'frontend#admin_dashboard', constraints: { path: /.*/ }
    root 'frontend#admin_dashboard'
  end

  # Tenant subdomain routes - serve hosted chat and tenant dashboard
  constraints subdomain: /^(?!admin|www|api).*/ do
    # Tenant dashboard routes
    get 'ask/manage/*path', to: 'frontend#tenant_dashboard', constraints: { path: /.*/ }
    get 'ask/manage', to: 'frontend#tenant_dashboard'

    # Hosted chat routes
    get 'ask/*path', to: 'frontend#hosted_chat', constraints: { path: /.*/ }
    get 'ask', to: 'frontend#hosted_chat'

    # Default to hosted chat for tenant subdomains
    root 'frontend#hosted_chat'
  end

  # Main domain routes (getaskaway.com)
  root 'frontend#landing'

  # API routes (preserve all existing functionality)
  namespace :api do
    namespace :v1 do
      # Webhook endpoints
      post 'webhooks/neetoform', to: 'webhooks#neetoform'
      # Health check endpoint
      get :health, to: 'health#show'

      # Public endpoints (no authentication required)
      resources :kb_sources, only: [:index, :create, :destroy] do
        post :ingest, on: :member
      end

      resource :widget_config, only: [:show, :update]
      post "chat/query", to: "chat#query"
      get "chat/conversation/:session_id", to: "chat#conversation"

      # Tenant management endpoints
      resources :tenants, only: [:show] do
        member do
          get :validate
        end
      end

      # Authentication endpoints
      namespace :auth do
        post :login
        get :callback
        post :register
        post :refresh
        post :logout
        get :me
      end

      # Admin endpoints (authentication required)
      namespace :admin do
        resources :tenants do
          member do
            get :validate_slug
          end

          resources :api_keys do
            member do
              post :regenerate
            end
          end

          resources :conversations do
            collection do
              get :export
            end
          end

          get 'analytics/dashboard', to: 'analytics#dashboard'
          get 'analytics/conversations', to: 'analytics#conversations'
          get 'analytics/messages', to: 'analytics#messages'

          # Qdrant management endpoints
          get 'qdrant-auth', to: 'qdrant#auth'
          get 'qdrant-status', to: 'qdrant#status'
        end
      end

      # Tenant Dashboard endpoints (for tenant users)
      namespace :tenant_dashboard do
        get 'dashboard', to: 'dashboard#show'

        resources :kb_sources, only: [:index, :create, :destroy] do
          post :ingest, on: :member
        end

        resource :widget_config, only: [:show, :update] do
          get :installation, on: :member
        end
      end
    end
  end
end
