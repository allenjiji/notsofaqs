# frozen_string_literal: true

module AppConstants
  # Admin emails that have full platform access
  ADMIN_EMAILS = [
    "allunaduvilaveettil@gmail.com"
  ].freeze

  # Subdomains that are reserved and cannot be used by tenants
  RESERVED_SUBDOMAINS = [
    "admin",
    "www",
    "api",
    # localchat, the free on-device tool, is served from local.getaskaway.com
    "local"
  ].freeze

  # Base domains for different environments
  BASE_DOMAIN_DEV = "localhost:3000"
  BASE_DOMAIN_PROD = "getaskaway.com"

  # Helper method to get the appropriate base domain based on environment
  def self.base_domain(env = Rails.env)
    case env
    when "development", "test"
      BASE_DOMAIN_DEV
    when "production"
      BASE_DOMAIN_PROD
    else
      BASE_DOMAIN_PROD # Default to production for safety
    end
  end

  # Helper method to check if a subdomain is reserved
  def self.reserved_subdomain?(subdomain)
    RESERVED_SUBDOMAINS.include?(subdomain&.downcase)
  end

  # Helper method to check if an email is an admin email
  def self.admin_email?(email)
    ADMIN_EMAILS.include?(email)
  end
end
