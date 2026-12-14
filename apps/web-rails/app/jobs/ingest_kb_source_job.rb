class IngestKbSourceJob < ApplicationJob
  queue_as :default

  MAX_DOCUMENT_BYTES = 10.megabytes
  FETCH_TIMEOUT_SECONDS = 20
  FETCH_OPEN_TIMEOUT_SECONDS = 5

  def perform(kb_source_id)
    kb = KbSource.find(kb_source_id)
    tenant_slug = kb.tenant.slug

    # Sources are either a URL to fetch or inline text captured at submission time.
    # There is deliberately no "read a path off the server's disk" branch: `filename`
    # is display metadata only. Reading a caller-supplied path here would let any
    # tenant user exfiltrate server files through the answer pipeline.
    # source_name is what the end user sees in a citation, so send the most
    # human-readable label we have rather than letting the AI service fall back
    # to a generic one.
    label = kb.display_name

    payload = case kb.kind
    when "url"
        [ { type: "url", tenant_id: tenant_slug, data: kb.url, source_name: label } ]
    when "pdf"
        kb.url.present? ? handle_remote_file(kb, "pdf", tenant_slug, label) : []
    when "markdown"
        if kb.content.present?
          [ { type: "md", tenant_id: tenant_slug, data: Base64.strict_encode64(kb.content), source_name: label } ]
        elsif kb.url.present?
          handle_remote_file(kb, "md", tenant_slug, label)
        else
          []
        end
    else
        []
    end

    return if payload.empty?

    Rails.logger.info "Sending ingest request for KB source #{kb.id}"
    resp = AiClient.ingest(payload)

    if resp.success?
      kb.update!(status: "ready", last_ingested_at: Time.current)
      Rails.logger.info "Successfully ingested KB source #{kb.id}"
    else
      Rails.logger.error "KB source #{kb.id}: ingest returned HTTP #{resp.status}: #{resp.body}"
      error_msg = "Ingestion failed (HTTP #{resp.status})"
      kb.update!(status: "failed", error: error_msg)
      Rails.logger.error error_msg
    end
  rescue => e
    error_msg = e.message
    kb&.update!(status: "failed", error: error_msg)
    Rails.logger.error "IngestKbSourceJob failed for KB source #{kb_source_id}: #{error_msg}"
    Rails.logger.error e.backtrace.join("\n")
    raise
  end

  private

  # Fetch a source document over HTTP.
  #
  # The URL originates from a form submission, so it is untrusted. We refuse
  # anything that is not plain http(s) to a public address, which keeps this from
  # becoming an SSRF pivot into cloud metadata endpoints or the private network
  # the Rails and AI services share.
  def handle_remote_file(kb, file_type, tenant_slug, source_name = nil)
    url = SafeUrl.validate!(kb.url)

    response = Faraday.get(url) do |req|
      req.options.timeout = FETCH_TIMEOUT_SECONDS
      req.options.open_timeout = FETCH_OPEN_TIMEOUT_SECONDS
    end

    unless response.success?
      Rails.logger.error "KB source #{kb.id}: fetch returned HTTP #{response.status}"
      return []
    end

    body = response.body.to_s
    if body.bytesize > MAX_DOCUMENT_BYTES
      Rails.logger.error "KB source #{kb.id}: document is #{body.bytesize} bytes, over the #{MAX_DOCUMENT_BYTES} byte limit"
      return []
    end

    [ { type: file_type, tenant_id: tenant_slug, data: Base64.strict_encode64(body), source_name: source_name } ]
  rescue SafeUrl::RejectedError => e
    Rails.logger.warn "KB source #{kb.id}: refused URL (#{e.message})"
    []
  rescue Faraday::Error => e
    Rails.logger.error "KB source #{kb.id}: fetch failed (#{e.class})"
    []
  end
end
