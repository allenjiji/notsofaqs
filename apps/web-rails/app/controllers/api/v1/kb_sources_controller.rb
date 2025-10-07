class Api::V1::KbSourcesController < ApplicationController
  before_action :set_tenant # implement how you load current tenant (e.g., from session in dashboard)

  def index
    render json: @tenant.kb_sources.order(created_at: :desc)
  end

  def create
    kb = @tenant.kb_sources.create!(kb_source_params.merge(status: "pending"))
    render json: kb, status: :created
  end

  def destroy
    kb = @tenant.kb_sources.find(params[:id])
    kb.destroy!
    head :no_content
  end

  def ingest
    kb = @tenant.kb_sources.find(params[:id])
    kb.update!(status: "ingesting")
    IngestKbSourceJob.perform_later(kb.id)  # Solid Queue job
    render json: { enqueued: true }
  end

  private

  def set_tenant
    # Use the tenant resolved by middleware, fallback to params for backward compatibility
    @tenant = current_tenant || Tenant.find_by!(slug: params[:tenant_id] || params[:tenant_slug] || "demo")
  end

  def kb_source_params
    params.require(:kb_source).permit(:kind, :url, :filename, :metadata)
  end
end
