# frozen_string_literal: true

module Api
  module V1
    class HealthController < ApplicationController

      def show
        # Basic health check
        status = {
          status: 'healthy',
          timestamp: Time.current.iso8601,
          version: Rails.application.class.module_parent_name::VERSION,
          environment: Rails.env
        }

        # Check database connection
        begin
          ActiveRecord::Base.connection.execute('SELECT 1')
          status[:database] = 'connected'
        rescue => e
          status[:database] = 'error'
          status[:database_error] = e.message
        end

        # Check AI API connection (optional)
        begin
          ai_base_url = ENV.fetch('AI_BASE_URL', nil)
          if ai_base_url.present?
            response = HTTParty.get("#{ai_base_url}/health", timeout: 5)
            status[:ai_api] = response.success? ? 'connected' : 'error'
          else
            status[:ai_api] = 'not_configured'
            status[:ai_api_error] = 'AI_BASE_URL environment variable not set'
          end
        rescue => e
          status[:ai_api] = 'error'
          status[:ai_api_error] = e.message
        end

        # Only fail health check if database is not connected
        # AI API failure should not fail the health check
        render json: status, status: status[:database] == 'connected' ? :ok : :service_unavailable
      end
    end
  end
end