class ApplicationController < ActionController::API
  include JwtAuthentication

  # Tenant context helper methods
  protected

  def current_tenant
    return @current_tenant if defined?(@current_tenant)

    tenant_slug = request.env["tenant.slug"]
    return nil unless tenant_slug.present?

    @current_tenant = Tenant.find_by(slug: tenant_slug)
  end

  def current_tenant!
    current_tenant || raise(ActiveRecord::RecordNotFound, "Tenant not found")
  end

  def tenant_resolved?
    request.env["tenant.resolved"] == true
  end

  def require_tenant
    unless current_tenant
      render json: { error: "Tenant not found" }, status: :not_found
    end
  end
end
