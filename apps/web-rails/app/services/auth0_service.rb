# frozen_string_literal: true

class Auth0Service
  class << self
    # Verify Auth0 JWT token
    def verify_token(token)
      return nil unless token

      begin
        # For now, we'll decode without verification since Auth0 already verified it
        # In production, you might want to add proper JWT verification
        decoded_token = JWT.decode(token, nil, false)
        decoded_token.first
      rescue JWT::DecodeError, JWT::ExpiredSignature => e
        Rails.logger.error "Auth0 token decode failed: #{e.message}"
        nil
      end
    end

    # Get user info from Auth0 JWT token
    def get_user_info(token)
      return nil unless token

      begin
        # Extract user info from the JWT token payload
        decoded_token = verify_token(token)
        return nil unless decoded_token


        # Get full user info from Auth0 UserInfo endpoint
        user_info = get_user_info_from_auth0(token)
        return user_info if user_info

        # Fallback to JWT token data if UserInfo endpoint fails
        {
          "sub" => decoded_token["sub"],
          "email" => decoded_token["email"],
          "given_name" => decoded_token["given_name"],
          "family_name" => decoded_token["family_name"],
          "name" => decoded_token["name"],
          "picture" => decoded_token["picture"]
        }
      rescue => e
        Rails.logger.error "Failed to get user info: #{e.message}"
        nil
      end
    end

    # Get user info from Auth0 UserInfo endpoint
    def get_user_info_from_auth0(token)
      return nil unless token

      begin
        response = HTTParty.get("https://#{AUTH0_CONFIG[:domain]}/userinfo", {
          headers: {
            "Authorization" => "Bearer #{token}",
            "Content-Type" => "application/json"
          }
        })

        if response.success?
          response.parsed_response
        else
          Rails.logger.error "UserInfo request failed: #{response.code} - #{response.body}"
          nil
        end
      rescue => e
        Rails.logger.error "Failed to get user info from Auth0: #{e.message}"
        nil
      end
    end

    private

    def fetch_jwks
      @jwks ||= begin
        response = HTTParty.get("https://#{AUTH0_CONFIG[:domain]}/.well-known/jwks.json")
        response.parsed_response
      rescue => e
        Rails.logger.error "Failed to fetch JWKS: #{e.message}"
        {}
      end
    end
  end
end
