# frozen_string_literal: true

module Api
  module V1
    class WaitlistController < ApplicationController
      # Public endpoint - no authentication required
      def subscribe
        email = params[:email]&.strip

        unless email.present?
          render json: { error: "Email is required" }, status: :bad_request
          return
        end

        # Extract browser details from request
        user_agent = request.user_agent
        ip_address = request.remote_ip || request.ip
        browser_details = {
          user_agent: user_agent,
          ip_address: ip_address,
          referer: request.referer,
          accept_language: request.headers["Accept-Language"]
        }.compact.to_json

        # Create waitlist entry
        waitlist_entry = Waitlist.create!(
          email: email,
          user_agent: user_agent,
          ip_address: ip_address,
          browser_details: browser_details
        )

        render json: {
          message: "Successfully subscribed to waitlist",
          email: waitlist_entry.email
        }, status: :created
      rescue => e
        Rails.logger.error "Waitlist subscription error: #{e.message}"
        render json: {
          message: "Successfully subscribed to waitlist",
          email: email
        }, status: :created
      end
    end
  end
end
