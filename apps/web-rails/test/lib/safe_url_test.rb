# frozen_string_literal: true

require "test_helper"

# Tenants supply the URLs the server fetches during ingestion, so these cases
# are the contract that keeps "ingest my FAQ page" from becoming "read the
# cloud metadata endpoint" or "reach a service only exposed internally".
class SafeUrlTest < ActiveSupport::TestCase
  PUBLIC_URLS = [
    "https://example.com/faq",
    "http://example.com/faq",
    "https://example.com/a/b?c=d#e"
  ].freeze

  BLOCKED_URLS = {
    "http://127.0.0.1:6333/collections" => "loopback by IP",
    "http://localhost/admin" => "loopback by name",
    "http://[::1]/" => "IPv6 loopback",
    "http://0.0.0.0/" => "unspecified address",
    "http://169.254.169.254/latest/meta-data/" => "cloud instance metadata",
    "http://metadata.google.internal/" => "GCP metadata hostname",
    "http://10.0.0.5/internal" => "RFC1918 10/8",
    "http://192.168.1.1/" => "RFC1918 192.168/16",
    "http://172.16.0.1/" => "RFC1918 172.16/12",
    "file:///etc/passwd" => "file scheme",
    "gopher://evil.example.com/" => "gopher scheme",
    "ftp://example.com/x" => "ftp scheme",
    "javascript:alert(1)" => "javascript scheme",
    "not a url at all" => "unparseable",
    "" => "empty",
    "http://" => "no host"
  }.freeze

  PUBLIC_URLS.each do |url|
    test "allows public URL #{url}" do
      assert_equal url, SafeUrl.validate!(url)
      assert SafeUrl.safe?(url)
    end
  end

  BLOCKED_URLS.each do |url, reason|
    test "refuses #{reason}: #{url}" do
      assert_not SafeUrl.safe?(url), "expected #{url.inspect} to be refused (#{reason})"
      assert_raises(SafeUrl::RejectedError) { SafeUrl.validate!(url) }
    end
  end

  test "reports why a URL was refused" do
    error = assert_raises(SafeUrl::RejectedError) { SafeUrl.validate!("file:///etc/passwd") }
    assert_match(/scheme/, error.message)

    error = assert_raises(SafeUrl::RejectedError) { SafeUrl.validate!("http://127.0.0.1/") }
    assert_match(/non-public address/, error.message)
  end

  test "refuses a public hostname that resolves to a private address" do
    # The realistic bypass: an attacker controls DNS for a name they own and
    # points it at an internal address, so checking the hostname alone is not
    # enough and the resolved addresses must be inspected.
    Addrinfo.stub(:getaddrinfo, [ Addrinfo.ip("10.1.2.3") ]) do
      assert_not SafeUrl.safe?("https://totally-innocent.example.com/faq")
    end
  end
end
