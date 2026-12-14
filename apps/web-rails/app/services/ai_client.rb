# frozen_string_literal: true

# HTTP client for the internal AI service.
#
# One place to configure the base URL, the shared-secret header and timeouts,
# so the chat path and the ingestion job cannot drift apart on any of them.
class AiClient
  class ConfigurationError < StandardError; end
  class RequestError < StandardError; end

  QUERY_TIMEOUT_SECONDS = 60
  INGEST_TIMEOUT_SECONDS = 120
  OPEN_TIMEOUT_SECONDS = 5

  def self.query(tenant_id:, question:)
    new.post("/query", { tenant_id: tenant_id, question: question }, QUERY_TIMEOUT_SECONDS)
  end

  def self.ingest(items)
    new.post("/ingest", items, INGEST_TIMEOUT_SECONDS)
  end

  def post(path, payload, timeout)
    Faraday.post("#{base_url}#{path}") do |req|
      req.headers["Content-Type"] = "application/json"
      # The AI service holds the OpenAI key and every tenant's vectors, and it
      # takes tenant_id as a request field. This header is what stops anyone
      # who can reach it from reading or poisoning another tenant's data.
      req.headers["X-Internal-Api-Key"] = internal_api_key
      req.body = payload.to_json
      req.options.timeout = timeout
      req.options.open_timeout = OPEN_TIMEOUT_SECONDS
    end
  rescue Faraday::Error => e
    raise RequestError, e.class.name
  end

  private

  def base_url
    ENV["AI_BASE_URL"].presence or raise ConfigurationError, "AI_BASE_URL is not set"
  end

  def internal_api_key
    ENV["INTERNAL_API_KEY"].presence or raise ConfigurationError, "INTERNAL_API_KEY is not set"
  end
end
