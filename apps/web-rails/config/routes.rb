Rails.application.routes.draw do
  # API routes (must come before frontend routes to avoid conflicts)
  namespace :api do
    namespace :v1 do
      # Webhook endpoints
      post "webhooks/neetoform", to: "webhooks#neetoform"
      # Health check endpoint
      get :health, to: "health#show"

      # Public endpoints (no authentication required)
      resources :kb_sources, only: [ :index, :create, :destroy ] do
        member do
          post :reingest
        end
      end

            # Tenant endpoints (public)
            get "tenants/:id/validate", to: "tenants#validate"
            get "tenants/:id", to: "tenants#show"

            # Chat endpoints (public)
            post "chat/query", to: "chat#query"
            get "chat/conversation", to: "chat#conversation"

            # Widget config endpoints (public)
            get "widget_config", to: "widget_configs#show"
            patch "widget_config", to: "widget_configs#update"

            # Waitlist endpoints (public)
            post "waitlist/subscribe", to: "waitlist#subscribe"

      # Auth endpoints
      post "auth/login", to: "auth#login"
      get "auth/callback", to: "auth#callback"
      post "auth/register", to: "auth#register"
      post "auth/refresh", to: "auth#refresh"
      post "auth/logout", to: "auth#logout"
      get "auth/me", to: "auth#me"

      # Tenant creation endpoints (authenticated)
      post "tenant_creation/create", to: "tenant_creation#create"
      get "tenant_creation/validate_slug", to: "tenant_creation#validate_slug"

      # Tenant dashboard endpoints (authenticated)
      namespace :tenant_dashboard do
        get "dashboard", to: "dashboard#show"
        resources :kb_sources, only: [ :index, :create, :destroy, :show ] do
          member do
            post :reingest
          end
        end
        get "widget_config", to: "widget_config#show"
        patch "widget_config", to: "widget_config#update"
        get "widget_config/installation", to: "widget_config#installation"
        get "conversations", to: "conversations#index"
        get "conversations/:id", to: "conversations#show"
        get "sessions", to: "sessions#index"
        get "sessions/:id", to: "sessions#show"
        get "analytics/dashboard", to: "analytics#dashboard"
        get "analytics/conversations", to: "analytics#conversations"
        get "analytics/messages", to: "analytics#messages"
      end

      # Admin endpoints (authenticated)
      namespace :admin do
        # Platform-wide analytics
        get "platform/analytics", to: "platform_analytics#show"

        resources :tenants, only: [ :index, :show, :create, :update, :destroy ] do
          member do
            get :validate_slug
          end
          resources :api_keys, only: [ :index, :show, :create, :update, :destroy ] do
            member do
              post :regenerate
            end
          end
          resources :conversations, only: [ :index, :show, :create, :update, :destroy ] do
            collection do
              get :export
            end
          end
          get "analytics/dashboard", to: "analytics#dashboard"
          get "analytics/conversations", to: "analytics#conversations"
          get "analytics/messages", to: "analytics#messages"
          get "qdrant-auth", to: "qdrant#auth"
          get "qdrant-status", to: "qdrant#status"
        end
      end
    end
  end

  # Frontend serving routes based on subdomain and path

  # Admin subdomain routes - serve admin dashboard
  constraints ->(request) {
    # Use hardcoded domains for route constraints to avoid loading issues
    if Rails.env.development?
      request.host.match?(/^admin\.localhost$/)
    else
      request.host.match?(/^admin\.getaskaway\.com$/)
    end
  } do
    # Admin dashboard asset routes (must come before the catch-all route)
    get "assets/*path", to: "frontend#serve_admin_dashboard_asset", constraints: { path: /.*/ }

    # Admin dashboard routes
    get "*path", to: "frontend#admin_dashboard", constraints: { path: /.*/ }
    get "/", to: "frontend#admin_dashboard"
  end

  # Demo subdomain routes (local development) - redirect to /ask by default
  constraints ->(request) { request.host.match?(/^demo\.localhost$/) } do
    # Asset routes (must come before the catch-all route)
    get "manage/assets/*path", to: "frontend#serve_tenant_dashboard_asset", constraints: { path: /.*/ }
    get "assets/*path", to: "frontend#serve_hosted_chat_asset", constraints: { path: /.*/ }

    # Tenant dashboard routes (authenticated)
    get "manage/*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
    get "manage", to: "frontend#tenant_dashboard"

    # Hosted chat routes (public)
    get "ask", to: "frontend#hosted_chat"

    # Default redirect to /ask for demo subdomain
    get "/", to: redirect("/ask")

    # Catch-all route for tenant dashboard (handles /callback, /login, etc.)
    get "*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
  end

  # Localhost tenant subdomain routes (local development) - serve hosted chat by default
  constraints ->(request) {
    request.host.match?(/^[^.]+\.localhost$/) && !request.host.match?(/^(demo|admin)\.localhost$/)
  } do
    # Asset routes (must come before the catch-all route)
    get "manage/assets/*path", to: "frontend#serve_tenant_dashboard_asset", constraints: { path: /.*/ }
    get "assets/*path", to: "frontend#serve_hosted_chat_asset", constraints: { path: /.*/ }

    # Tenant dashboard routes (authenticated)
    get "manage/*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
    get "manage", to: "frontend#tenant_dashboard"

    # Hosted chat routes (public)
    get "ask", to: "frontend#hosted_chat"

    # Default to hosted chat for tenant subdomains
    get "/", to: "frontend#hosted_chat"

    # Catch-all route for tenant dashboard (handles /callback, /login, etc.)
    get "*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
  end

  # Production tenant subdomain routes - redirect root to hosted chat
  constraints ->(request) {
    if Rails.env.development?
      request.host.match?(/^[^.]+\.localhost$/) &&
      !request.host.match?(/^admin\.localhost$/)
    else
      request.host.match?(/^[^.]+\.getaskaway\.com$/) &&
      !request.host.match?(/^admin\.getaskaway\.com$/)
    end
  } do
    # Asset routes (must come before the catch-all route)
    get "manage/assets/*path", to: "frontend#serve_tenant_dashboard_asset", constraints: { path: /.*/ }
    get "assets/*path", to: "frontend#serve_hosted_chat_asset", constraints: { path: /.*/ }

    # Tenant dashboard routes (authenticated - login page if not signed in)
    get "manage/*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
    get "manage", to: "frontend#tenant_dashboard"

    # Hosted chat routes (public)
    get "ask", to: "frontend#hosted_chat"

    # Default redirect to /ask (hosted chat) for production tenant subdomains
    get "/", to: redirect("/ask")

    # Catch-all route for tenant dashboard (handles /callback, /login, etc.)
    get "*path", to: "frontend#tenant_dashboard", constraints: { path: /.*/ }
  end

  # Main domain routes (localhost and getaskaway.com)
  constraints ->(request) {
    if Rails.env.development?
      request.host.match?(/^(localhost|localhost:3000)$/)
    else
      request.host.match?(/^getaskaway\.com$/)
    end
  } do
    root "frontend#landing"

    # Tenant creation flow
    get "create-app", to: "frontend#tenant_creation"
    get "callback", to: "frontend#tenant_creation"
  end

  # Landing page routes
  get "landing", to: "frontend#landing"

  # Static asset serving for frontend applications
  get "landing-page/assets/*path", to: "frontend#serve_asset", constraints: { path: /.*/ }
  get "admin-dashboard/assets/*path", to: "frontend#serve_asset", constraints: { path: /.*/ }
  get "tenant-dashboard/assets/*path", to: "frontend#serve_asset", constraints: { path: /.*/ }
  get "hosted-chat/assets/*path", to: "frontend#serve_asset", constraints: { path: /.*/ }
  get "tenant-creation/assets/*path", to: "frontend#serve_asset", constraints: { path: /.*/ }

  # Hosted chat routes for main domain
  constraints ->(request) { request.host.match?(/^localhost$/) } do
    get "assets/*path", to: "frontend#serve_hosted_chat_asset", constraints: { path: /.*/ }
  end

  # Static assets (favicons, etc.) for frontend applications
  get "vite.svg", to: "frontend#serve_static_asset"
  get "favicon.ico", to: "frontend#serve_static_asset"
  get "robots.txt", to: "frontend#serve_static_asset"

  # Health check endpoint for Railway
  get "/up", to: "api/v1/health#show"
end
