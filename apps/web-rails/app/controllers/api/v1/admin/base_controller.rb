# frozen_string_literal: true

module Api
  module V1
    module Admin
      class BaseController < ApplicationController
        before_action :authenticate_user!
        before_action :ensure_admin_or_tenant_user

        private



        def ensure_admin_or_tenant_user
          unless current_user&.admin? || current_user&.tenant_user?
            render json: { error: "Forbidden" }, status: :forbidden
          end
        end

        def ensure_admin
          unless current_user&.admin? && AppConstants.admin_email?(current_user.email)
            render json: { error: "Admin access required" }, status: :forbidden
          end
        end

        def current_tenant_for_user
          return current_tenant if current_user&.admin?
          return current_user.tenants.first if current_user&.tenant_user?
          nil
        end
      end
    end
  end
end
