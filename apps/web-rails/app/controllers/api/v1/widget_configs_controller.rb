# Public, read-only tenant branding for the hosted chat UI.
# Writes are handled by Api::V1::TenantDashboard::WidgetConfigsController, which authenticates.
class Api::V1::WidgetConfigsController < ApplicationController
  before_action :set_tenant

  def show
    # Do not persist on a public GET: fall back to an unsaved default.
    cfg = @tenant.widget_config || @tenant.build_widget_config(bubble_text: "Ask AI", position: "right")
    render json: {
      bubble_text: cfg.bubble_text,
      position: cfg.position,
      primary_color: cfg.primary_color || @tenant.primary_color,
      secondary_color: cfg.secondary_color,
      logo_url: @tenant.logo_url,
      theme: cfg.theme || {}
    }
  end

  private

  def set_tenant
    # Tenant comes from the subdomain (TenantResolver middleware). The explicit
    # params fallback is a development convenience only - in production the
    # subdomain is the sole source of truth.
    slug = params[:tenant_id] || params[:tenant_slug]
    slug ||= "demo" if Rails.env.development?
    @tenant = current_tenant || Tenant.find_by!(slug: slug)
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Tenant not found" }, status: :not_found
  end
end
