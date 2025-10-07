class Api::V1::ChatController < ApplicationController
  # For widget/hosted chat, validate public key + origin whitelist
  before_action :identify_tenant_by_pubkey

  def query
    question   = params.require(:question)
    tenant_id  = @tenant.slug

    # Call FastAPI /query
    ai_base = ENV.fetch("AI_BASE_URL", "http://ai:8000")
    resp = Faraday.post("#{ai_base}/query") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = { tenant_id: tenant_id, question: question }.to_json
      # Optional: internal service auth header (HMAC)
      # req.headers["X-Internal-Auth"] = ENV["INTERNAL_TOKEN"]
    end

    if resp.success?
      render json: JSON.parse(resp.body)
    else
      render json: { error: "AI query failed", status: resp.status }, status: :bad_gateway
    end
  end

  private

  def identify_tenant_by_pubkey
    pub = request.headers["X-NONFAQS-PUBKEY"] || params[:pubkey]
    api_key = ApiKey.find_by!(public_key: pub)
    @tenant = api_key.tenant

    # Optional: enforce domain whitelist in production
    # origin = request.headers["Origin"]
    # allowed = Array(@tenant.domain_whitelist).any? { |d| origin&.include?(d) }
    # render json: { error: "Origin not allowed" }, status: :forbidden unless allowed
  end
end
