# frozen_string_literal: true

require "test_helper"

# Regression guards for the authentication bypass.
#
# Before the fix, POST /api/v1/auth/login read identity straight from a
# `user_info` request parameter. Since User.from_auth0 assigns the admin role
# by email, anyone could mint a platform admin token by naming the admin
# address, with no valid Auth0 token involved.
class AuthSecurityTest < ActionDispatch::IntegrationTest
  ADMIN_EMAIL = "admin@example.test"

  setup do
    # Any JWKS fetch must fail rather than reach the network, so a token that
    # gets as far as signature verification cannot accidentally pass.
    stub_request(:get, "https://test.auth0.com/.well-known/jwks.json")
      .to_return(status: 200, body: { keys: [] }.to_json,
                 headers: { "Content-Type" => "application/json" })
    Rails.cache.clear
  end

  test "login refuses a body-supplied identity" do
    post "/api/v1/auth/login",
         params: { user_info: { sub: "auth0|attacker", email: ADMIN_EMAIL, name: "A B" } },
         headers: { "Authorization" => "Bearer not-a-real-token" },
         as: :json

    assert_response :unauthorized
    assert_nil User.find_by(email: ADMIN_EMAIL), "no user should have been created"
  end

  test "login refuses a body-supplied identity even with no token at all" do
    post "/api/v1/auth/login",
         params: { user_info: { sub: "auth0|attacker", email: ADMIN_EMAIL } },
         as: :json

    assert_response :unauthorized
  end

  test "login refuses an unsigned token" do
    forged = JWT.encode({ sub: "auth0|attacker", email: ADMIN_EMAIL }, nil, "none")

    post "/api/v1/auth/login",
         headers: { "Authorization" => "Bearer #{forged}" },
         as: :json

    assert_response :unauthorized
  end

  test "login refuses a token signed with the platform's own secret" do
    # The platform secret must not be accepted in place of Auth0's key: these
    # are different trust domains and confusing them is an auth bypass.
    forged = JWT.encode(
      { sub: "auth0|attacker", email: ADMIN_EMAIL, exp: 1.hour.from_now.to_i },
      ENV["JWT_SECRET_KEY"], "HS256"
    )

    post "/api/v1/auth/login",
         headers: { "Authorization" => "Bearer #{forged}" },
         as: :json

    assert_response :unauthorized
  end

  test "callback refuses a body-supplied identity" do
    # No `as: :json` here: a GET with params and that option is dispatched as a
    # POST by integration tests, which would 404 on the wrong route.
    get "/api/v1/auth/callback",
        params: { user_info: { sub: "auth0|attacker", email: ADMIN_EMAIL } }

    assert_response :unauthorized
    assert_nil User.find_by(email: ADMIN_EMAIL)
  end
end

# The platform's own JWTs, issued after a successful Auth0 login.
class PlatformTokenTest < ActionDispatch::IntegrationTest
  test "an endpoint rejects a request with no token" do
    get "/api/v1/auth/me", as: :json
    assert_response :unauthorized
  end

  test "an endpoint accepts a correctly signed token" do
    user = create_user
    get "/api/v1/auth/me", headers: auth_headers(user), as: :json
    assert_response :success
  end

  test "a token signed with the wrong secret is rejected" do
    user = create_user
    forged = JWT.encode(
      { sub: user.id, exp: 1.hour.from_now.to_i }, "the-wrong-secret", "HS256"
    )

    get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{forged}" }, as: :json
    assert_response :unauthorized
  end

  test "an alg-none token is rejected" do
    # Pinning the algorithm is what stops this: without it the library may
    # accept whatever the token's own header claims.
    user = create_user
    forged = JWT.encode({ sub: user.id, exp: 1.hour.from_now.to_i }, nil, "none")

    get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{forged}" }, as: :json
    assert_response :unauthorized
  end

  test "an expired token is rejected" do
    user = create_user
    get "/api/v1/auth/me",
        headers: auth_headers(user, exp: 1.hour.ago.to_i), as: :json
    assert_response :unauthorized
  end

  test "a denylisted token is rejected after logout" do
    # The denylist used to be written on logout but never read, so logging out
    # did not actually end the session.
    user = create_user
    jti = SecureRandom.uuid
    headers = auth_headers(user, jti: jti)

    get "/api/v1/auth/me", headers: headers, as: :json
    assert_response :success

    post "/api/v1/auth/logout", headers: headers, as: :json
    assert_response :no_content

    get "/api/v1/auth/me", headers: headers, as: :json
    assert_response :unauthorized, "token should stop working once denylisted"
  end

  test "a malformed authorization header is rejected" do
    [ "Bearer", "Basic abc123", "garbage", "Bearer  " ].each do |header|
      get "/api/v1/auth/me", headers: { "Authorization" => header }, as: :json
      assert_response :unauthorized, "expected #{header.inspect} to be rejected"
    end
  end
end

# Endpoints that used to be reachable with no authentication at all.
class RemovedPublicEndpointsTest < ActionDispatch::IntegrationTest
  # Asserted against the route set directly: an integration request for an
  # unrecognised path is rendered as a 404 by the middleware rather than
  # raising, so assert_raises around `get` would pass for the wrong reason.
  def assert_no_route(path, method)
    assert_raises(ActionController::RoutingError, "#{method.upcase} #{path} should not route") do
      Rails.application.routes.recognize_path(path, method: method)
    end
  end

  test "public kb_sources endpoints no longer exist" do
    # These let any caller list, create or delete knowledge base sources for
    # any tenant by passing tenant_id, and `filename` fed a File.read.
    %i[get post patch put delete].each { |verb| assert_no_route("/api/v1/kb_sources", verb) }
    assert_no_route("/api/v1/kb_sources/1", :delete)
    assert_no_route("/api/v1/kb_sources/1/reingest", :post)
  end

  test "widget config cannot be written without authentication" do
    # Public reads stay; writes moved to the authenticated namespace.
    assert_no_route("/api/v1/widget_config", :patch)
    assert_no_route("/api/v1/widget_config", :put)

    patch "/api/v1/widget_config", params: { tenant: create_tenant.slug }
    assert_response :not_found
  end

  test "the qdrant key-echo endpoint no longer exists" do
    assert_no_route("/api/v1/admin/tenants/1/qdrant-auth", :get)
  end

  test "widget config can still be read publicly" do
    # The hosted chat UI needs tenant branding before anyone logs in.
    tenant = create_tenant(slug: "readable")
    get "/api/v1/widget_config", params: { tenant: tenant.slug }
    assert_response :success
  end

  test "reading widget config does not create a database row" do
    tenant = create_tenant(slug: "nowrite")
    assert_no_difference -> { WidgetConfig.count } do
      get "/api/v1/widget_config", params: { tenant: tenant.slug }
    end
  end
end
