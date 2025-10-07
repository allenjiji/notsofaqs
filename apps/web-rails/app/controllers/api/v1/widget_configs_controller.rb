class Api::V1::WidgetConfigsController < ApplicationController
  before_action :set_tenant

  def show
    cfg = @tenant.widget_config || @tenant.create_widget_config!(bubble_text: "Ask AI", position: "right")
    render json: {
      bubble_text: cfg.bubble_text,
      position: cfg.position,
      primary_color: cfg.primary_color || @tenant.primary_color,
      logo_url: @tenant.logo_url,
      theme: cfg.theme || {}
    }
  end

  def update
    cfg = @tenant.widget_config || @tenant.build_widget_config
    cfg.update!(params.require(:widget_config).permit(:bubble_text, :position, :primary_color, :secondary_color, theme: {}))
    render json: cfg
  end

  private

  def set_tenant
    @tenant = Tenant.find_by!(slug: params[:tenant_id] || params[:tenant_slug] || "demo")
  end
end
