# frozen_string_literal: true

class Api::V1::WebhooksController < ApplicationController
  before_action :verify_webhook_signature, only: [:neetoform]

  def neetoform
    begin
      webhook_data = params[:webhook]

      # Extract user email from query params or submission data
      user_email = extract_user_email(webhook_data)

      # Find or create tenant based on user email
      tenant = find_tenant_by_email(user_email)

      if tenant.nil?
        Rails.logger.error "No tenant found for email: #{user_email}"
        render json: { error: 'Tenant not found' }, status: :not_found
        return
      end

      # Process the webhook data and create KB sources
      result = NeetoFormWebhookService.new(tenant, webhook_data).process

      if result[:success]
        render json: {
          message: 'Webhook processed successfully',
          kb_sources_created: result[:kb_sources_created],
          submission_id: webhook_data[:id]
        }
      else
        render json: {
          error: 'Failed to process webhook',
          details: result[:errors]
        }, status: :unprocessable_entity
      end

    rescue => e
      Rails.logger.error "NeetoForm webhook error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render json: { error: 'Internal server error' }, status: :internal_server_error
    end
  end

  private

  def verify_webhook_signature
    # Implements NeetoForm webhook signature verification using a shared secret from ENV.
    # Looks for signature in both "X-neeto-webhook-signature" and "X-neeto-hook-secret-sha-256" headers.

    secret = ENV.fetch("NEETOFORM_WEBHOOK_SECRET")
    return false if secret.blank?

    # Support both signature headers as per NeetoForm docs/example
    provided_signature = request.headers["X-NEETO-WEBHOOK-SIGNATURE"] ||
                         request.headers["X-NEETO-HOOK-SECRET-SHA-256"]

    if provided_signature.present? && provided_signature.start_with?("sha256=")
      provided_signature = provided_signature.split("sha256=").last
    end

    raw_body = request.raw_post
    computed_digest = OpenSSL::HMAC.hexdigest("SHA256", secret, raw_body)

    if provided_signature.blank? || !ActiveSupport::SecurityUtils.secure_compare(computed_digest, provided_signature)
      Rails.logger.warn "Invalid NeetoForm webhook signature"
      render json: { error: "Invalid webhook signature" }, status: :unauthorized
      return false
    end
    true
  end

  def extract_user_email(webhook_data)
    # Try to extract email from various possible locations
    # This might need adjustment based on how NeetoForm sends the email

    # Check if email is in the submission data
    if webhook_data[:answers] && webhook_data[:answers][:email]
      return webhook_data[:answers][:email][:value]
    end

    # Check if email is in query params (from the form embed)
    if params[:email].present?
      return params[:email]
    end

    # Check if email is in the submission_info
    if webhook_data[:submission_info] && webhook_data[:submission_info][:email]
      return webhook_data[:submission_info][:email]
    end

    # Fallback: try to find by submission ID or other means
    Rails.logger.warn "Could not extract email from webhook data: #{webhook_data.inspect}"
    nil
  end

  def find_tenant_by_email(email)
    return nil if email.blank?

    # Find user by email and get their tenant
    user = User.find_by(email: email)
    return user&.tenant
  end
end
