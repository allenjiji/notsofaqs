# frozen_string_literal: true

module Api
  module V1
class HealthController < ApplicationController
  # Skip tenant resolution for health checks
  # skip_before_action :require_tenant

      # GET /api/v1/health
      def show
        health_status = {
          status: 'ok',
          timestamp: Time.current.iso8601,
          version: Rails.application.class.module_parent_name.underscore,
          environment: Rails.env,
          database: database_status,
          redis: redis_status,
          ai_service: ai_service_status
        }

        http_status = health_status[:database][:status] == 'ok' ? :ok : :service_unavailable

        render json: health_status, status: http_status
      end

      private

      def database_status
        ActiveRecord::Base.connection.execute('SELECT 1')
        { status: 'ok', message: 'Database connection successful' }
      rescue => e
        { status: 'error', message: e.message }
      end

      def redis_status
        Rails.cache.write('health_check', 'ok', expires_in: 1.second)
        Rails.cache.read('health_check') == 'ok' ?
          { status: 'ok', message: 'Redis connection successful' } :
          { status: 'error', message: 'Redis read/write failed' }
      rescue => e
        { status: 'error', message: e.message }
      end

      def ai_service_status
        ai_base_url = ENV.fetch('AI_BASE_URL', 'http://ai:8000')
        response = Faraday.get("#{ai_base_url}/health", {}, { timeout: 5 })

        if response.success?
          { status: 'ok', message: 'AI service responding' }
        else
          { status: 'error', message: "AI service returned #{response.status}" }
        end
      rescue => e
        { status: 'error', message: e.message }
      end
    end
  end
end
