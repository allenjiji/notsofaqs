# frozen_string_literal: true

ENV["RAILS_ENV"] ||= "test"

# Set before the app loads: config reads these at boot and several of them have
# no safe default.
# Assigned with a blank check rather than ||=: compose passes unset variables
# through as empty strings, which are not nil and so would survive ||=.
{
  "JWT_SECRET_KEY" => "test-jwt-secret-key-not-used-anywhere-real",
  "INTERNAL_API_KEY" => "test-internal-api-key",
  "AI_BASE_URL" => "http://ai.test",
  "AUTH0_DOMAIN" => "test.auth0.com",
  "AUTH0_CLIENT_ID" => "test-client-id",
  "AUTH0_CLIENT_SECRET" => "test-client-secret",
  "AUTH0_AUDIENCE" => "https://test.auth0.com/api/v2/",
  "ADMIN_EMAILS" => "admin@example.test",
  "NEETOFORM_WEBHOOK_SECRET" => "test-webhook-secret"
}.each do |key, value|
  ENV[key] = value if ENV[key].nil? || ENV[key].empty?
end

require_relative "../config/environment"
require "rails/test_help"
require "webmock/minitest"
require "minitest/mock"

# Nothing in this suite should reach the network.
WebMock.disable_net_connect!(allow_localhost: false)

module ActiveSupport
  class TestCase
    parallelize(workers: 1)

    # Issue a platform JWT the way AuthController does, so tests exercise the
    # real verification path rather than stubbing around it.
    def platform_token_for(user, overrides = {})
      payload = {
        sub: user.id,
        email: user.email,
        role: user.role,
        iat: Time.current.to_i,
        exp: 24.hours.from_now.to_i,
        jti: SecureRandom.uuid
      }.merge(overrides)

      JWT.encode(payload, ENV["JWT_SECRET_KEY"], "HS256")
    end

    def auth_headers(user, overrides = {})
      { "Authorization" => "Bearer #{platform_token_for(user, overrides)}" }
    end

    def create_user(role: "tenant_user", email: nil)
      User.create!(
        email: email || "user-#{SecureRandom.hex(4)}@example.test",
        first_name: "Test",
        last_name: "User",
        role: role,
        active: true,
        auth0_id: "auth0|#{SecureRandom.hex(8)}"
      )
    end

    # Tenant belongs_to :user and the association is required, so an owner is
    # created unless the caller supplies one.
    def create_tenant(user: nil, slug: nil)
      Tenant.create!(
        slug: slug || "t#{SecureRandom.hex(4)}",
        name: "Test Tenant",
        plan: "free",
        status: "active",
        primary_color: "#3b82f6",
        user: user || create_user
      )
    end
  end
end
