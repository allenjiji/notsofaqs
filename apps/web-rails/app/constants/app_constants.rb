# frozen_string_literal: true

module AppConstants
  # Emails granted full platform access, supplied as a comma-separated
  # ADMIN_EMAILS environment variable.
  #
  # Deliberately not hard-coded: a committed address is both personal data in a
  # public repository and a published answer to "which account should I try to
  # impersonate?". An empty list means nobody gets admin, which is the correct
  # default for a fresh checkout.
  def self.admin_emails
    @admin_emails ||= ENV.fetch("ADMIN_EMAILS", "")
                         .split(",")
                         .map { |email| email.strip.downcase }
                         .reject(&:empty?)
                         .freeze
  end

  # Subdomains that are reserved and cannot be used by tenants
  RESERVED_SUBDOMAINS = [
    "admin",
    "www",
    "api"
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
    return false if email.blank?

    admin_emails.include?(email.to_s.strip.downcase)
  end
end
