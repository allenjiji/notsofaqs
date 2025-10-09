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

        # Check AI API connection
        begin
          # Simple ping to AI API
          response = HTTParty.get("#{ENV['AI_BASE_URL']}/health", timeout: 5)
          status[:ai_api] = response.success? ? 'connected' : 'error'
        rescue => e
          status[:ai_api] = 'error'
          status[:ai_api_error] = e.message
        end

        render json: status, status: status[:database] == 'connected' ? :ok : :service_unavailable
      end
    end
  end
end