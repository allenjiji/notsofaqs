# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    # Development origins
    if Rails.env.development?
      origins "http://localhost:5173", "http://localhost:5174", "http://localhost:5175",
              "http://localhost:3000", "http://admin.localhost:3000",
              /^http:\/\/[a-zA-Z0-9-]+\.localhost:3000$/
    end

    # Production origins
    if Rails.env.production?
      allowed_origins = ENV["ALLOWED_ORIGINS"]&.split(",") || []
      origins allowed_origins,
              "https://getaskaway.com", "https://admin.getaskaway.com",
              /^https:\/\/[a-zA-Z0-9-]+\.getaskaway\.com$/
    end

    resource "/api/*",
      headers: :any,
      methods: [ :get, :post, :put, :patch, :delete, :options ],
      expose: [ "X-Request-Id" ]
  end
end
