# frozen_string_literal: true

module Api
  module V1
    module Admin
      class QdrantController < BaseController
        before_action :ensure_admin

        def auth
          # Get Qdrant access token from AI API
          ai_base_url = ENV["AI_BASE_URL"]
          admin_api_key = ENV["ADMIN_API_KEY"]

          unless admin_api_key
            render json: { error: "Admin API key not configured" }, status: :internal_server_error
            return
          end

          begin
            response = Faraday.get("#{ai_base_url}/admin/qdrant-auth") do |req|
              req.headers["X-API-Key"] = admin_api_key
              req.headers["Content-Type"] = "application/json"
            end

            if response.success?
              render json: JSON.parse(response.body)
            else
              render json: { error: "Failed to get Qdrant access token" }, status: :bad_gateway
            end
          rescue => e
            Rails.logger.error "Qdrant auth error: #{e.message}"
            render json: { error: "Failed to connect to AI API" }, status: :bad_gateway
          end
        end

        def status
          # Get Qdrant status from AI API
          ai_base_url = ENV["AI_BASE_URL"]
          admin_api_key = ENV["ADMIN_API_KEY"]

          unless admin_api_key
            render json: { error: "Admin API key not configured" }, status: :internal_server_error
            return
          end

          begin
            response = Faraday.get("#{ai_base_url}/admin/qdrant-status") do |req|
              req.headers["X-API-Key"] = admin_api_key
              req.headers["Content-Type"] = "application/json"
            end

            if response.success?
              render json: JSON.parse(response.body)
            else
              render json: { error: "Failed to get Qdrant status" }, status: :bad_gateway
            end
          rescue => e
            Rails.logger.error "Qdrant status error: #{e.message}"
            render json: { error: "Failed to connect to AI API" }, status: :bad_gateway
          end
        end
      end
    end
  end
end
