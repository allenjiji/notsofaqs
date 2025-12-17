# frozen_string_literal: true

Devise.setup do |config|
  config.jwt do |jwt|
    jwt.secret = ENV["DEVISE_JWT_SECRET_KEY"] || "your-secret-key-for-development-only"
    jwt.dispatch_requests = [
      [ "POST", %r{^/api/v1/auth/login$} ]
    ]
    jwt.revocation_requests = [
      [ "DELETE", %r{^/api/v1/auth/logout$} ]
    ]
    jwt.expiration_time = 24.hours.to_i
  end
end
