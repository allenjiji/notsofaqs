# frozen_string_literal: true

module Api
  module V1
class AuthController < ApplicationController
  # Skip tenant resolution for auth endpoints
  # skip_before_action :require_tenant, only: [:login, :register, :refresh]

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: auth_params[:email])

        if user&.valid_password?(auth_params[:password]) && user.active?
          token = generate_jwt_token(user)
          render json: {
            user: user_json(user),
            token: token
          }
        else
          render json: { error: 'Invalid credentials' }, status: :unauthorized
        end
      end

      # POST /api/v1/auth/register
      def register
        user = User.new(register_params)
        user.password = auth_params[:password]
        user.active = true
        user.role = 'tenant_user' # Default role for new users

        if user.save
          token = generate_jwt_token(user)
          render json: {
            user: user_json(user),
            token: token
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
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
          render json: {
            user: user_json(current_user),
            tenant: current_user.tenant ? tenant_json(current_user.tenant) : nil
          }
        else
          render json: { error: 'Not authenticated' }, status: :unauthorized
        end
      end

      private

      def auth_params
        params.require(:user).permit(:email, :password)
      end

      def register_params
        params.require(:user).permit(:email, :first_name, :last_name, :tenant_id)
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
        ENV['DEVISE_JWT_SECRET_KEY'] || 'your-secret-key-for-development-only'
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
    end
  end
end
