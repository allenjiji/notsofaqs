# frozen_string_literal: true

module Api
  module V1
    module Tenant
      class BaseController < ApplicationController
        before_action :authenticate_user!
        before_action :authorize_tenant_user!
        before_action :set_tenant_from_user

        private

        def authenticate_user!
          render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
        end

        def authorize_tenant_user!
          render json: { error: 'Forbidden' }, status: :forbidden unless current_user&.tenant_user?
        end

        def current_user
          @current_user ||= User.find(jwt_payload['sub']) if jwt_payload
        rescue ActiveRecord::RecordNotFound
          nil
        end

        def set_tenant_from_user
          @tenant = current_user.tenant if current_user&.tenant_user?
          render json: { error: 'Tenant not found' }, status: :not_found unless @tenant
        end

        def jwt_payload
          @jwt_payload ||= begin
            token = request.headers['Authorization']&.split(' ')&.last
            return nil unless token

            JWT.decode(token, jwt_secret).first
          rescue JWT::DecodeError, JWT::ExpiredSignature
            nil
          end
        end

        def jwt_secret
          ENV['DEVISE_JWT_SECRET_KEY'] || 'your-secret-key-for-development-only'
        end
      end
    end
  end
end
