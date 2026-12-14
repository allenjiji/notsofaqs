# frozen_string_literal: true

require "test_helper"

# Webhooks create knowledge base entries, so an unsigned one is an unauthenticated
# write into what the assistant will later treat as truth.
class WebhooksSecurityTest < ActionDispatch::IntegrationTest
  PAYLOAD = { webhook: { id: "sub_1", answers: {} } }.freeze
  SECRET = "test-webhook-secret"

  setup { ENV["NEETOFORM_WEBHOOK_SECRET"] = SECRET }

  def signature_for(body, secret = SECRET)
    OpenSSL::HMAC.hexdigest("SHA256", secret, body)
  end

  test "rejects a webhook with no signature" do
    post "/api/v1/webhooks/neetoform", params: PAYLOAD, as: :json
    assert_response :unauthorized
  end

  test "rejects a webhook with a wrong signature" do
    post "/api/v1/webhooks/neetoform",
         params: PAYLOAD,
         headers: { "X-NEETO-WEBHOOK-SIGNATURE" => "sha256=#{'0' * 64}" },
         as: :json
    assert_response :unauthorized
  end

  test "rejects a signature of the wrong length" do
    # secure_compare raises on a length mismatch, so the length is checked
    # first rather than letting that become a 500 or an oracle.
    post "/api/v1/webhooks/neetoform",
         params: PAYLOAD,
         headers: { "X-NEETO-WEBHOOK-SIGNATURE" => "sha256=abc" },
         as: :json
    assert_response :unauthorized
  end

  test "rejects every webhook when the secret is not configured" do
    # This used to `return false` without rendering. A before_action only halts
    # when it renders, so an unset secret meant every unsigned webhook was
    # processed.
    original = ENV["NEETOFORM_WEBHOOK_SECRET"]
    ENV["NEETOFORM_WEBHOOK_SECRET"] = ""

    post "/api/v1/webhooks/neetoform", params: PAYLOAD, as: :json
    assert_response :service_unavailable
  ensure
    ENV["NEETOFORM_WEBHOOK_SECRET"] = original
  end

  test "accepts a correctly signed webhook" do
    body = PAYLOAD.to_json
    post "/api/v1/webhooks/neetoform",
         params: body,
         headers: {
           "Content-Type" => "application/json",
           "X-NEETO-WEBHOOK-SIGNATURE" => "sha256=#{signature_for(body)}"
         }

    # Signature verification passed; tenant resolution then fails for this
    # fixture, which is a 404 rather than a 401.
    assert_not_equal 401, response.status
  end
end
