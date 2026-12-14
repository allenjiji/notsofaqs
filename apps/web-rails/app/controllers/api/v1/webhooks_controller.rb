# frozen_string_literal: true

class Api::V1::WebhooksController < ApplicationController
  before_action :verify_webhook_signature, only: [ :neetoform ]

  def neetoform
    begin
      webhook_data = params[:webhook]

      # Extract tenant_id and email from webhook data
      tenant_id = extract_tenant_id(webhook_data)
      user_email = extract_user_email(webhook_data)

      # Prepare webhook data with both tenant_id and email for resolution
      webhook_data_with_identifiers = webhook_data.merge(
        tenant_id: tenant_id,
        email: user_email
      )

      # Resolve tenant using the enhanced service method
      tenant = NeetoFormWebhookService.resolve_tenant(webhook_data_with_identifiers)

      if tenant.nil?
        Rails.logger.error "No tenant found for tenant_id: #{tenant_id}, email: #{user_email}"
        render json: { error: "Tenant not found" }, status: :not_found
        return
      end

      # Process the webhook data and create KB sources
      result = NeetoFormWebhookService.new(tenant, webhook_data).process

      if result[:success]
        render json: {
          message: "Webhook processed successfully",
          kb_sources_created: result[:kb_sources_created],
          submission_id: webhook_data[:id]
        }
      else
        render json: {
          error: "Failed to process webhook",
          details: result[:errors]
        }, status: :unprocessable_entity
      end

    rescue => e
      Rails.logger.error "NeetoForm webhook error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render json: { error: "Internal server error" }, status: :internal_server_error
    end
  end

  private

  # Verifies the HMAC-SHA256 signature on an inbound form webhook.
  #
  # `return false` does NOT halt a before_action - only rendering does. The
  # previous version returned false on a missing secret without rendering, so a
  # deployment with NEETOFORM_WEBHOOK_SECRET unset silently accepted every
  # unsigned webhook, and webhooks create knowledge-base entries.
  def verify_webhook_signature
    secret = ENV["NEETOFORM_WEBHOOK_SECRET"]

    if secret.blank?
      Rails.logger.error "NEETOFORM_WEBHOOK_SECRET is not configured; rejecting webhook"
      render json: { error: "Webhook verification is not configured" }, status: :service_unavailable
      return
    end

    # NeetoForm has used both header spellings.
    provided = request.headers["X-NEETO-WEBHOOK-SIGNATURE"] ||
               request.headers["X-NEETO-HOOK-SECRET-SHA-256"]
    provided = provided.to_s.delete_prefix("sha256=")

    expected = OpenSSL::HMAC.hexdigest("SHA256", secret, request.raw_post)

    # secure_compare raises on length mismatch, so guard on length first rather
    # than letting an attacker distinguish "wrong length" from "wrong digest".
    unless provided.bytesize == expected.bytesize &&
           ActiveSupport::SecurityUtils.secure_compare(expected, provided)
      Rails.logger.warn "Rejected webhook with invalid signature"
      render json: { error: "Invalid webhook signature" }, status: :unauthorized
      nil
    end
  end

  def extract_tenant_id(webhook_data)
    # Try to extract tenant_id from various possible locations

    # Check if tenant_id is in the submission data
    if webhook_data[:answers] && webhook_data[:answers][:tenant_id]
      return webhook_data[:answers][:tenant_id][:value]
    end

    # Check if tenant_id is in query params (from the form embed)
    if params[:tenant_id].present?
      return params[:tenant_id]
    end

    # Check if tenant_id is in the submission_info
    if webhook_data[:submission_info] && webhook_data[:submission_info][:tenant_id]
      return webhook_data[:submission_info][:tenant_id]
    end

    nil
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
end
