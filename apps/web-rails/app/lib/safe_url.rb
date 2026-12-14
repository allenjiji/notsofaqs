# frozen_string_literal: true

# Validates URLs that came from users before the server fetches them.
#
# Without this, "give us the URL of your FAQ page" is a request to make the
# server issue arbitrary HTTP requests from inside the private network. The
# classic targets are cloud instance-metadata endpoints (169.254.169.254) and
# sibling services that are only reachable internally, such as Qdrant and the
# AI API in this deployment.
#
# The check resolves DNS and inspects every address the name maps to, because a
# public hostname is free to resolve to a private address.
module SafeUrl
  class RejectedError < StandardError; end

  ALLOWED_SCHEMES = %w[http https].freeze

  # Hostnames that must never be fetched regardless of what they resolve to.
  BLOCKED_HOSTS = %w[localhost metadata.google.internal metadata].freeze

  def self.validate!(raw_url)
    uri = begin
      URI.parse(raw_url.to_s.strip)
    rescue URI::InvalidURIError
      raise RejectedError, "malformed URL"
    end

    unless ALLOWED_SCHEMES.include?(uri.scheme)
      raise RejectedError, "scheme #{uri.scheme.inspect} is not allowed"
    end

    host = uri.host
    raise RejectedError, "URL has no host" if host.blank?
    raise RejectedError, "host is blocked" if BLOCKED_HOSTS.include?(host.downcase)

    addresses = resolve(host)
    raise RejectedError, "host does not resolve" if addresses.empty?

    addresses.each do |addr|
      if internal_address?(addr)
        raise RejectedError, "host resolves to the non-public address #{addr}"
      end
    end

    uri.to_s
  end

  # Returns true when the URL is safe to fetch, false otherwise. Use when a
  # boolean reads better than rescuing.
  def self.safe?(raw_url)
    validate!(raw_url)
    true
  rescue RejectedError
    false
  end

  def self.resolve(host)
    Addrinfo.getaddrinfo(host, nil, nil, :STREAM).map { |ai| IPAddr.new(ai.ip_address) }
  rescue SocketError, IPAddr::InvalidAddressError
    []
  end
  private_class_method :resolve

  def self.internal_address?(addr)
    addr.loopback? ||
      addr.private? ||
      addr.link_local? ||
      unspecified?(addr) ||
      unique_local?(addr)
  end
  private_class_method :internal_address?

  def self.unspecified?(addr)
    addr.to_s == "0.0.0.0" || addr.to_s == "::"
  end
  private_class_method :unspecified?

  # fc00::/7 - the IPv6 equivalent of RFC1918 space, which IPAddr#private?
  # does not cover on every Ruby version.
  def self.unique_local?(addr)
    addr.ipv6? && IPAddr.new("fc00::/7").include?(addr)
  end
  private_class_method :unique_local?
end
