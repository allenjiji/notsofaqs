# frozen_string_literal: true

# Auth0 Configuration - Client-side only, no OmniAuth middleware needed

# Auth0 configuration constants
AUTH0_CONFIG = {
  domain: ENV["AUTH0_DOMAIN"],
  client_id: ENV["AUTH0_CLIENT_ID"],
  client_secret: ENV["AUTH0_CLIENT_SECRET"],
  audience: ENV["AUTH0_AUDIENCE"],
  issuer: "https://#{ENV['AUTH0_DOMAIN']}/",
  algorithms: [ "RS256" ]
}.freeze
