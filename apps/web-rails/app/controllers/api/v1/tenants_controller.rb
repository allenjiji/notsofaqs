class Api::V1::TenantsController < ApplicationController
  before_action :set_tenant, only: [:show, :validate]

  def show
    render json: {
      id: @tenant.id,
      slug: @tenant.slug,
      name: @tenant.name,
      plan: @tenant.plan,
      status: @tenant.status,
      primary_color: @tenant.primary_color,
      logo_url: @tenant.logo_url,
      domain_whitelist: @tenant.domain_whitelist,
      created_at: @tenant.created_at,
      updated_at: @tenant.updated_at
    }
  end

  def validate
    pubkey = request.headers["X-NONFAQS-PUBKEY"] || params[:pubkey]

    if pubkey.blank?
      render json: { error: "Public key required" }, status: :bad_request
      return
    end

    begin
      api_key = ApiKey.find_by!(public_key: pubkey, tenant: @tenant)

      if api_key.status == 'active'
        render json: {
          valid: true,
          tenant_id: @tenant.id,
          tenant_slug: @tenant.slug,
          api_key_id: api_key.id
        }
      else
        render json: {
          valid: false,
          error: "API key is not active"
        }, status: :forbidden
      end
    rescue ActiveRecord::RecordNotFound
      render json: {
        valid: false,
        error: "Invalid tenant or API key combination"
      }, status: :not_found
    end
  end

  private

  def set_tenant
    @tenant = Tenant.find_by!(slug: params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Tenant not found" }, status: :not_found
  end
end
