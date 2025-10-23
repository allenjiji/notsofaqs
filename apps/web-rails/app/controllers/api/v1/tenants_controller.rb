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

    # For hosted chat, allow validation without specific API key
    # This enables clean URLs like /c/tenant without requiring API keys in the URL
    if pubkey.blank? || pubkey.start_with?('pub_')
      # Check if tenant is active and has at least one active API key
      if @tenant.status == 'active' && @tenant.api_keys.where(status: 'active').exists?
        render json: {
          valid: true,
          tenant_id: @tenant.id,
          tenant_slug: @tenant.slug,
          api_key_id: @tenant.api_keys.where(status: 'active').first.id
        }
        return
      else
        render json: {
          valid: false,
          error: "Tenant is not active or has no valid API keys"
        }, status: :forbidden
        return
      end
    end

    # For specific API key validation (widget/API usage)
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
