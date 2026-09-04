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
      env["tenant.slug"] = tenant_slug
      env["tenant.resolved"] = true
    else
      env["tenant.resolved"] = false
    end

    @app.call(env)
  end

  private

  def extract_tenant_from_request(request)
    # Priority 1: Extract from subdomain
    tenant_from_subdomain = extract_from_subdomain(request.host)
    return tenant_from_subdomain if tenant_from_subdomain.present?

    # Priority 2: Extract from query parameter (development fallback)
    tenant_from_query = request.params["tenant"]
    return tenant_from_query if tenant_from_query.present?

    # Priority 3: Default tenant for development
    return "demo" if Rails.env.development?

    nil
  end

  def extract_from_subdomain(host)
    # Define reserved subdomains locally to avoid loading issues.
    # Keep in sync with AppConstants::RESERVED_SUBDOMAINS and the shared-constants package.
    reserved_subdomains = [ "admin", "www", "api", "local" ]

    # Handle localhost subdomains (development)
    if host.include?(".localhost")
      subdomain = host.split(".localhost").first
      return subdomain if subdomain.present? && !reserved_subdomains.include?(subdomain)
    end

    # Handle localhost.localdomain subdomains (legacy development)
    if host.include?(".localhost.localdomain")
      subdomain = host.split(".localhost.localdomain").first
      return subdomain if subdomain.present? && !reserved_subdomains.include?(subdomain)
    end

    # Handle production domain (e.g., tenant.getaskaway.com)
    if host.include?(".getaskaway.com")
      subdomain = host.split(".getaskaway.com").first
      return subdomain if subdomain.present? && !reserved_subdomains.include?(subdomain)
    end

    # Handle legacy production domains (e.g., tenant.notsofaq.com)
    if host.include?(".notsofaq.com")
      subdomain = host.split(".notsofaq.com").first
      return subdomain if subdomain.present? && !reserved_subdomains.include?(subdomain)
    end

    # Handle other domain patterns
    parts = host.split(".")
    return nil if parts.length < 2

    # Skip reserved subdomains
    subdomain = parts.first
    return nil if reserved_subdomains.include?(subdomain)

    subdomain
  end
end
