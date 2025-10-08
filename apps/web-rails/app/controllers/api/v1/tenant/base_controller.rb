# frozen_string_literal: true

module Api
  module V1
    module TenantDashboard
      class BaseController < ApplicationController
        before_action :authenticate_user!
        before_action :authorize_tenant_user!
        before_action :set_tenant_from_user

        private

        def authenticate_user!
          render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
        end

        def authorize_tenant_user!
          Rails.logger.info "=== TENANT AUTHORIZATION DEBUG ==="
          Rails.logger.info "Current user: #{current_user.inspect}"
          Rails.logger.info "User role: #{current_user&.role}"
          Rails.logger.info "Is tenant_user?: #{current_user&.tenant_user?}"
          Rails.logger.info "Is admin?: #{current_user&.admin?}"

          # Allow both tenant_users and admins to access tenant endpoints
          unless current_user&.tenant_user? || current_user&.admin?
            Rails.logger.error "User is not authorized. Role: #{current_user&.role}"
            render json: { error: 'Forbidden' }, status: :forbidden
          end
        end

        def current_user
          @current_user ||= begin
            payload = jwt_payload
            Rails.logger.info "=== JWT PAYLOAD DEBUG ==="
            Rails.logger.info "JWT payload: #{payload.inspect}"
            if payload
              user = User.find(payload['sub'])
              Rails.logger.info "Found user: #{user.inspect}"
              user
            else
              Rails.logger.error "No JWT payload found"
              nil
            end
          end
        rescue ActiveRecord::RecordNotFound => e
          Rails.logger.error "User not found: #{e.message}"
          nil
        end

        def set_tenant_from_user
          # For tenant_users, get their assigned tenant
          if current_user&.tenant_user?
            @tenant = current_user.tenant

            # If user doesn't have a tenant, create one automatically
            if @tenant.nil?
              @tenant = create_tenant_for_user(current_user)
            end
          elsif current_user&.admin?
            # For admins, we need to determine which tenant they're managing
            # For now, let's create a default tenant or use the first available tenant
            @tenant = Tenant.first || create_default_tenant_for_admin(current_user)
          end

          render json: { error: 'Tenant not found' }, status: :not_found unless @tenant
        end

        def create_tenant_for_user(user)
          # Generate a unique slug based on user's name and email
          base_slug = "#{user.first_name.downcase}-#{user.last_name.downcase}".gsub(/[^a-z0-9-]/, '')
          slug = base_slug
          counter = 1

          # Ensure slug is unique
          while Tenant.exists?(slug: slug)
            slug = "#{base_slug}-#{counter}"
            counter += 1
          end

          # Create tenant
          tenant = Tenant.create!(
            slug: slug,
            name: "#{user.first_name} #{user.last_name}'s Organization",
            plan: 'free',
            status: 'active',
            primary_color: '#3b82f6'
          )

          # Assign tenant to user
          user.update!(tenant: tenant)

          # Create default API key
          tenant.api_keys.create!(
            public_key: "pub_#{tenant.slug}_#{SecureRandom.hex(8)}",
            secret_digest: BCrypt::Password.create(SecureRandom.hex(16)),
            status: 'active'
          )

          # Create default widget config
          tenant.create_widget_config!(
            bubble_text: 'Ask AI',
            position: 'right',
            primary_color: '#3b82f6'
          )

          tenant
        end

        def create_default_tenant_for_admin(admin_user)
          # Create a default tenant for admin testing
          tenant = Tenant.create!(
            slug: 'admin-default',
            name: 'Admin Default Tenant',
            plan: 'free',
            status: 'active',
            primary_color: '#3b82f6'
          )

          # Create default API key
          tenant.api_keys.create!(
            public_key: "pub_#{tenant.slug}_#{SecureRandom.hex(8)}",
            secret_digest: BCrypt::Password.create(SecureRandom.hex(16)),
            status: 'active'
          )

          # Create default widget config
          tenant.create_widget_config!(
            bubble_text: 'Ask AI',
            position: 'right',
            primary_color: '#3b82f6'
          )

          tenant
        end

        def jwt_payload
          @jwt_payload ||= begin
            auth_header = request.headers['Authorization']
            Rails.logger.info "=== JWT TOKEN DEBUG ==="
            Rails.logger.info "Authorization header: #{auth_header}"

            token = auth_header&.split(' ')&.last
            Rails.logger.info "Extracted token: #{token ? 'Present' : 'Missing'}"
            return nil unless token

            decoded = JWT.decode(token, jwt_secret).first
            Rails.logger.info "Decoded payload: #{decoded.inspect}"
            decoded
          rescue JWT::DecodeError, JWT::ExpiredSignature => e
            Rails.logger.error "JWT decode error: #{e.message}"
            nil
          end
        end

        def jwt_secret
          ENV['JWT_SECRET_KEY'] || Rails.application.secret_key_base
        end
      end
    end
  end
end
