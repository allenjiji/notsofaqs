# frozen_string_literal: true

# Session handling for the platform's own JWTs (the ones this API issues after
# an Auth0 login, not the Auth0 tokens themselves).
#
# This used to be copy-pasted into five controllers, which is how the algorithm
# pin and the denylist check came to be missing from all of them.
module JwtAuthentication
  extend ActiveSupport::Concern

  # Pinned explicitly. Letting the library infer the algorithm from the token is
  # how `alg: none` and RS256/HS256 confusion attacks get in.
  JWT_ALGORITHM = "HS256"

  private

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = begin
      payload = jwt_payload
      payload && User.find_by(id: payload["sub"])
    end
  end

  def authenticate_user!
    render json: { error: "Unauthorized" }, status: :unauthorized unless current_user
  end

  def jwt_payload
    return @jwt_payload if defined?(@jwt_payload)

    @jwt_payload = decode_jwt(bearer_token)
  end

  def bearer_token
    header = request.headers["Authorization"]
    return nil if header.blank?

    scheme, token = header.split(" ", 2)
    return nil unless scheme&.casecmp("bearer")&.zero?

    token.presence
  end

  def decode_jwt(token)
    return nil if token.blank?

    payload, = JWT.decode(
      token,
      jwt_secret,
      true,
      algorithm: JWT_ALGORITHM,
      verify_expiration: true
    )

    # A logout records the token's jti here. Without this check the denylist
    # was written but never read, so "log out" left the token fully usable
    # until it expired on its own.
    return nil if payload["jti"].present? && JwtDenylist.exists?(jti: payload["jti"])

    payload
  rescue JWT::DecodeError
    nil
  end

  def jwt_secret
    ENV["JWT_SECRET_KEY"].presence || Rails.application.secret_key_base
  end
end
