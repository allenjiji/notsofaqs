# frozen_string_literal: true

module Api
  module V1
    module Admin
      class BaseController < ApplicationController
        before_action :authenticate_user!
        before_action :ensure_admin_or_tenant_user

        private

        def current_user
          @current_user ||= User.find(jwt_payload['sub']) if jwt_payload
        rescue ActiveRecord::RecordNotFound
          nil
        end

        def authenticate_user!
          render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
        end

        def ensure_admin_or_tenant_user
          unless current_user&.admin? || current_user&.tenant_user?
            render json: { error: 'Forbidden' }, status: :forbidden
          end
        end

        def ensure_admin
          unless current_user&.admin? && current_user.email == 'allunaduvilaveettil@gmail.com'
            render json: { error: 'Admin access required' }, status: :forbidden
          end
        end

        def current_tenant_for_user
          return current_tenant if current_user&.admin?
          return current_user.tenant if current_user&.tenant_user?
          nil
        end

        def jwt_payload
          @jwt_payload ||= JWT.decode(
            request.headers['Authorization']&.split(' ')&.last,
            jwt_secret
          ).first
        rescue JWT::DecodeError, JWT::ExpiredSignature
          nil
        end

        def jwt_secret
          ENV['JWT_SECRET_KEY'] || Rails.application.secret_key_base
        end
      end
    end
  end
end
