# frozen_string_literal: true

# Verifies Auth0-issued access tokens.
#
# Tokens arrive from the browser, so they are attacker-controlled until proven
# otherwise. Verification checks the RS256 signature against Auth0's published
# JWKS, plus the issuer, audience and expiry. A token that fails any of those
# yields nil and the caller must treat the request as unauthenticated.
class Auth0Service
  # Auth0 rotates signing keys, so the key set is cached briefly rather than
  # for the process lifetime, and a token naming an unknown `kid` forces one
  # refetch before being rejected.
  JWKS_CACHE_KEY = "auth0:jwks"
  JWKS_CACHE_TTL = 10.minutes
  HTTP_TIMEOUT_SECONDS = 5

  class << self
    # Returns the verified token claims, or nil when the token is not valid.
    def verify_token(token)
      return nil if token.blank?

      claims, = JWT.decode(
        token,
        nil,
        true,
        algorithms: AUTH0_CONFIG[:algorithms],
        iss: AUTH0_CONFIG[:issuer],
        verify_iss: true,
        aud: AUTH0_CONFIG[:audience],
        verify_aud: AUTH0_CONFIG[:audience].present?,
        verify_expiration: true,
        jwks: ->(options) { jwks(force_refresh: options[:invalidate]) }
      )
      claims
    rescue JWT::DecodeError => e
      # Covers expired, bad signature, wrong issuer/audience and unknown kid.
      Rails.logger.warn "Auth0 token rejected: #{e.class}"
      nil
    end

    # Resolves the profile for a verified token.
    #
    # The UserInfo endpoint is authoritative; the token's own claims are the
    # fallback. Either way the token is verified first, so `sub` and `email`
    # cannot be chosen by the caller.
    def get_user_info(token)
      claims = verify_token(token)
      return nil unless claims

      profile = fetch_userinfo(token)
      return profile if profile.present?

      {
        "sub" => claims["sub"],
        "email" => claims["email"],
        "given_name" => claims["given_name"],
        "family_name" => claims["family_name"],
        "name" => claims["name"],
        "picture" => claims["picture"]
      }
    end

    private

    def fetch_userinfo(token)
      response = HTTParty.get(
        "https://#{AUTH0_CONFIG[:domain]}/userinfo",
        headers: { "Authorization" => "Bearer #{token}" },
        timeout: HTTP_TIMEOUT_SECONDS
      )

      return response.parsed_response if response.success?

      Rails.logger.warn "Auth0 UserInfo returned HTTP #{response.code}"
      nil
    rescue StandardError => e
      Rails.logger.warn "Auth0 UserInfo request failed: #{e.class}"
      nil
    end

    def jwks(force_refresh: false)
      Rails.cache.delete(JWKS_CACHE_KEY) if force_refresh

      cached = Rails.cache.fetch(JWKS_CACHE_KEY, expires_in: JWKS_CACHE_TTL) do
        fetch_jwks
      end

      # Never cache an empty key set: that would lock out every token until the
      # TTL expired.
      Rails.cache.delete(JWKS_CACHE_KEY) if cached.blank? || cached["keys"].blank?

      cached || { "keys" => [] }
    end

    def fetch_jwks
      response = HTTParty.get(
        "https://#{AUTH0_CONFIG[:domain]}/.well-known/jwks.json",
        timeout: HTTP_TIMEOUT_SECONDS
      )
      return response.parsed_response if response.success?

      Rails.logger.error "Auth0 JWKS fetch returned HTTP #{response.code}"
      { "keys" => [] }
    rescue StandardError => e
      Rails.logger.error "Auth0 JWKS fetch failed: #{e.class}"
      { "keys" => [] }
    end
  end
end
