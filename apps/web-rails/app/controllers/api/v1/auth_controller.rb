# frozen_string_literal: true

module Api
  module V1
class AuthController < ApplicationController
  # Skip tenant resolution for auth endpoints
  # skip_before_action :require_tenant, only: [:login, :register, :refresh]

      # POST /api/v1/auth/login
      def login
        # Get Auth0 token from Authorization header
        auth0_token = request.headers['Authorization']&.split(' ')&.last

        unless auth0_token
          render json: { error: 'Authorization token required' }, status: :unauthorized
          return
        end

        # Try to get user info from request body first (from frontend)
        user_info = params[:user_info]

        # If not in body, try to get from Auth0 token
        if user_info.blank?
          user_info = Auth0Service.get_user_info(auth0_token)
        end

        unless user_info
          render json: { error: 'Failed to get user info from token' }, status: :unauthorized
          return
        end
        # Find or create user
        user = User.from_auth0(user_info)

        unless user&.active?
          render json: { error: 'User account is inactive' }, status: :unauthorized
          return
        end

        # Ensure user has a tenant (create one if needed)
        tenant = get_tenant_for_user(user)
        unless tenant
          render json: { error: 'Failed to assign tenant to user' }, status: :internal_server_error
          return
        end

        # Generate our own JWT token
        token = generate_jwt_token(user)
        render json: {
          user: user_json(user),
          token: token
        }
      end

      # GET /api/v1/auth/callback
      def callback
        # Handle Auth0 callback - this would typically be called by Auth0 after successful authentication
        # The user info would be passed as query parameters or in the request body
        user_info = params[:user_info] || JSON.parse(request.body.read)['user_info']

        unless user_info
          render json: { error: 'User info required' }, status: :bad_request
          return
        end

        # Find or create user
        user = User.from_auth0(user_info)

        unless user&.active?
          render json: { error: 'User account is inactive' }, status: :unauthorized
          return
        end

        # Generate our own JWT token
        token = generate_jwt_token(user)

        # Redirect to frontend with token (or return JSON for API usage)
        if request.format.html?
          redirect_to "#{ENV['FRONTEND_URL']}?token=#{token}"
        else
          render json: {
            user: user_json(user),
            token: token
          }
        end
      end

      # POST /api/v1/auth/register
      def register
        # Registration is now handled through Auth0
        render json: { error: 'Registration must be done through Auth0' }, status: :method_not_allowed
      end

      # POST /api/v1/auth/refresh
      def refresh
        # This would typically validate the refresh token
        # For now, we'll just return a new token if the current one is valid
        if current_user
          token = generate_jwt_token(current_user)
          render json: {
            user: user_json(current_user),
            token: token
          }
        else
          render json: { error: 'Invalid token' }, status: :unauthorized
        end
      end

      # POST /api/v1/auth/logout
      def logout
        # Add token to denylist
        if jwt_payload
          JwtDenylist.create!(
            jti: jwt_payload['jti'],
            exp: Time.at(jwt_payload['exp'])
          )
        end

        head :no_content
      end

      # GET /api/v1/auth/me
      def me
        if current_user
          # Get tenant information for both tenant users and admins
          tenant = get_tenant_for_user(current_user)

          render json: {
            user: user_json(current_user),
            tenant: tenant ? tenant_json(tenant) : nil
          }
        else
          render json: { error: 'Not authenticated' }, status: :unauthorized
        end
      end


      private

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

      def generate_jwt_token(user)
        payload = {
          sub: user.id,
          email: user.email,
          role: user.role,
          tenant_id: user.tenant_id,
          iat: Time.current.to_i,
          exp: 24.hours.from_now.to_i,
          jti: SecureRandom.uuid
        }

        JWT.encode(payload, jwt_secret)
      end

      def jwt_secret
        ENV['JWT_SECRET_KEY'] || Rails.application.secret_key_base
      end

      def user_json(user)
        {
          id: user.id,
          email: user.email,
          first_name: user.first_name,
          last_name: user.last_name,
          full_name: user.full_name,
          role: user.role,
          active: user.active,
          tenant_id: user.tenant_id,
          auth0_id: user.auth0_id,
          auth0_picture: user.auth0_picture,
          created_at: user.created_at
        }
      end

      def tenant_json(tenant)
        {
          id: tenant.id,
          slug: tenant.slug,
          name: tenant.name,
          plan: tenant.plan,
          status: tenant.status
        }
      end

      def get_tenant_for_user(user)
        # For tenant_users, get their assigned tenant
        if user.tenant_user?
          tenant = user.tenant

          # If user doesn't have a tenant, create one automatically
          if tenant.nil?
            tenant = create_tenant_for_user(user)
          end

          tenant
        elsif user.admin?
          # For admins, get the first available tenant or create a default one
          tenant = Tenant.first || create_default_tenant_for_admin(user)
          tenant
        else
          nil
        end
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
    end
  end
end
