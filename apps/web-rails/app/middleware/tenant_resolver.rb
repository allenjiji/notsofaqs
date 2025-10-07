# frozen_string_literal: true

# Middleware to extract tenant from subdomain and set it in request context
# Handles both subdomain (production) and query param (development fallback)
class TenantResolver
  def initialize(app)
    @app = app
  end

  def call(env)
    request = ActionDispatch::Request.new(env)

    # Extract tenant from subdomain or query parameter
    tenant_slug = extract_tenant_from_request(request)

    # Set tenant context for the request
    if tenant_slug.present?
      env['tenant.slug'] = tenant_slug
      env['tenant.resolved'] = true
    else
      env['tenant.resolved'] = false
    end

    @app.call(env)
  end

  private

  def extract_tenant_from_request(request)
    # Priority 1: Extract from subdomain
    tenant_from_subdomain = extract_from_subdomain(request.host)
    return tenant_from_subdomain if tenant_from_subdomain.present?

    # Priority 2: Extract from query parameter (development fallback)
    tenant_from_query = request.params['tenant']
    return tenant_from_query if tenant_from_query.present?

    # Priority 3: Default tenant for development
    return 'demo' if Rails.env.development?

    nil
  end

  def extract_from_subdomain(host)
    # Handle localhost.localdomain subdomains
    if host.include?('.localhost.localdomain')
      subdomain = host.split('.localhost.localdomain').first
      return subdomain if subdomain.present? && subdomain != 'www'
    end

    # Handle production domains (e.g., tenant.notsofaq.com)
    if host.include?('.notsofaq.com')
      subdomain = host.split('.notsofaq.com').first
      return subdomain if subdomain.present? && subdomain != 'www'
    end

    # Handle other domain patterns
    parts = host.split('.')
    return nil if parts.length < 2

    # Skip common prefixes
    subdomain = parts.first
    return nil if %w[www api app platform dashboard].include?(subdomain)

    subdomain
  end
end
