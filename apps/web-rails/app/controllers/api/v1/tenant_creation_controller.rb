# frozen_string_literal: true

module Api
  module V1
    class TenantCreationController < ApplicationController
      before_action :authenticate_user!

      # POST /api/v1/tenant_creation/create
      def create
        # Check if user already has a tenant
        if current_user.tenant.present?
          render json: {
            error: 'User already has a tenant',
            tenant: {
              slug: current_user.tenant.slug,
              name: current_user.tenant.name
            }
          }, status: :conflict
          return
        end

        # Validate slug
        slug = params[:slug]&.downcase&.strip
        unless slug.present? && slug.match?(/\A[a-z0-9-]+\z/)
          render json: { error: 'Invalid slug format. Use only lowercase letters, numbers, and hyphens.' }, status: :unprocessable_entity
          return
        end

        # Check if slug is reserved
        if AppConstants.reserved_subdomain?(slug)
          render json: { error: 'This subdomain is reserved and cannot be used.' }, status: :unprocessable_entity
          return
        end

        # Check if slug is available
        if Tenant.exists?(slug: slug)
          render json: { error: 'Slug is already taken' }, status: :conflict
          return
        end

        # Create tenant
        tenant = Tenant.new(
          slug: slug,
          name: params[:name] || "#{current_user.first_name} #{current_user.last_name}'s Organization",
          plan: 'free',
          status: 'active',
          primary_color: params[:primary_color] || '#3b82f6'
        )

        if tenant.save
          # Assign tenant to user
          current_user.update!(tenant: tenant)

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
            primary_color: tenant.primary_color
          )

          render json: {
            tenant: {
              id: tenant.id,
              slug: tenant.slug,
              name: tenant.name,
              plan: tenant.plan,
              status: tenant.status,
              primary_color: tenant.primary_color
            }
          }, status: :created
        else
          render json: { errors: tenant.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/tenant_creation/validate_slug
      def validate_slug
        slug = params[:slug]&.downcase&.strip

        unless slug.present?
          render json: { valid: false, error: 'Slug is required' }, status: :unprocessable_entity
          return
        end

        unless slug.match?(/\A[a-z0-9-]+\z/)
          render json: { valid: false, error: 'Invalid slug format. Use only lowercase letters, numbers, and hyphens.' }, status: :unprocessable_entity
          return
        end

        if AppConstants.reserved_subdomain?(slug)
          render json: { valid: false, error: 'This subdomain is reserved and cannot be used.' }, status: :unprocessable_entity
          return
        end

        if Tenant.exists?(slug: slug)
          render json: { valid: false, error: 'Slug is already taken' }, status: :conflict
        else
          render json: { valid: true, message: 'Slug is available' }
        end
      end

      private

      def authenticate_user!
        render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
      end

      def current_user
        @current_user ||= User.find(jwt_payload['sub']) if jwt_payload
      rescue ActiveRecord::RecordNotFound
        nil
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
        ENV['JWT_SECRET_KEY'] || Rails.application.secret_key_base
      end
    end
  end
end
