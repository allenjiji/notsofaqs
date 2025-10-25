class Api::V1::TenantsController < ApplicationController
  before_action :set_tenant, only: [:show, :validate]
  before_action :authenticate_user!, only: [:create, :validate_slug]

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

  # POST /api/v1/tenants/create
  def create
    # Check if user already has a tenant
    if current_user.tenant.present?
      render json: {
        error: 'User already has a tenant',
        tenant: {
          slug: current_user.tenant.slug,
          name: current_user.tenant.name
        }
      }, status: :conflict
      return
    end

    # Validate slug
    slug = params[:slug]&.downcase&.strip
    unless slug.present? && slug.match?(/\A[a-z0-9-]+\z/)
      render json: { error: 'Invalid slug format. Use only lowercase letters, numbers, and hyphens.' }, status: :unprocessable_entity
      return
    end

    # Check if slug is reserved
    if AppConstants.reserved_subdomain?(slug)
      render json: { error: 'This subdomain is reserved and cannot be used.' }, status: :unprocessable_entity
      return
    end

    # Check if slug is available
    if Tenant.exists?(slug: slug)
      render json: { error: 'Slug is already taken' }, status: :conflict
      return
    end

    # Create tenant
    tenant = Tenant.new(
      slug: slug,
      name: params[:name] || "#{current_user.first_name} #{current_user.last_name}'s Organization",
      plan: 'free',
      status: 'active',
      primary_color: params[:primary_color] || '#3b82f6'
    )

    if tenant.save
      # Assign tenant to user
      current_user.update!(tenant: tenant)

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
        primary_color: tenant.primary_color
      )

      render json: {
        tenant: {
          id: tenant.id,
          slug: tenant.slug,
          name: tenant.name,
          plan: tenant.plan,
          status: tenant.status,
          primary_color: tenant.primary_color
        }
      }, status: :created
    else
      render json: { errors: tenant.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # GET /api/v1/tenants/validate_slug
  def validate_slug
    slug = params[:slug]&.downcase&.strip

    unless slug.present?
      render json: { valid: false, error: 'Slug is required' }, status: :unprocessable_entity
      return
    end

    unless slug.match?(/\A[a-z0-9-]+\z/)
      render json: { valid: false, error: 'Invalid slug format. Use only lowercase letters, numbers, and hyphens.' }, status: :unprocessable_entity
      return
    end

    if AppConstants.reserved_subdomain?(slug)
      render json: { valid: false, error: 'This subdomain is reserved and cannot be used.' }, status: :unprocessable_entity
      return
    end

    if Tenant.exists?(slug: slug)
      render json: { valid: false, error: 'Slug is already taken' }, status: :conflict
    else
      render json: { valid: true, message: 'Slug is available' }
    end
  end

  private

  def set_tenant
    @tenant = Tenant.find_by!(slug: params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Tenant not found" }, status: :not_found
  end

  def authenticate_user!
    render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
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

  def jwt_secret
    ENV['JWT_SECRET_KEY'] || Rails.application.secret_key_base
  end
end
