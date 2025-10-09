class IngestKbSourceJob < ApplicationJob
  queue_as :default

  def perform(kb_source_id)
    kb = KbSource.find(kb_source_id)
    tenant_slug = kb.tenant.slug

    payload = case kb.kind
      when "url"
        [{ type: "url", tenant_id: tenant_slug, data: kb.url }]
      when "pdf"
        if kb.url.present? && kb.metadata&.dig("source") == "neetoform"
          # Handle NeetoForm file URLs
          handle_neetoform_file(kb, "pdf", tenant_slug)
        elsif kb.filename.present?
          # Handle local files
          b64 = Base64.strict_encode64(File.read(kb.filename))
          [{ type: "pdf", tenant_id: tenant_slug, data: b64 }]
        else
          []
        end
      when "markdown"
        if kb.metadata&.dig("content").present?
          # Handle text content from NeetoForm
          b64 = Base64.strict_encode64(kb.metadata["content"])
          [{ type: "md", tenant_id: tenant_slug, data: b64 }]
        elsif kb.url.present? && kb.metadata&.dig("source") == "neetoform"
          # Handle NeetoForm file URLs for markdown files
          handle_neetoform_file(kb, "md", tenant_slug)
        elsif kb.filename.present?
          # Handle local files
          b64 = Base64.strict_encode64(File.read(kb.filename))
          [{ type: "md", tenant_id: tenant_slug, data: b64 }]
        else
          []
        end
      else
        []
      end

    return if payload.empty?

    ai_base = ENV.fetch("AI_BASE_URL", "http://localhost:8000")
    Rails.logger.info "Sending ingest request to #{ai_base} for KB source #{kb.id}"

    resp = Faraday.post("#{ai_base}/ingest") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end

    if resp.success?
      kb.update!(status: "ready", last_ingested_at: Time.current)
      Rails.logger.info "Successfully ingested KB source #{kb.id}"
    else
      error_msg = "FastAPI ingest failed: #{resp.status} #{resp.body}"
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

  def handle_neetoform_file(kb, file_type, tenant_slug)
    begin
      # Download the file from NeetoForm URL
      response = Faraday.get(kb.url)

      if response.success?
        # Convert to base64
        b64 = Base64.strict_encode64(response.body)
        [{ type: file_type, tenant_id: tenant_slug, data: b64 }]
      else
        Rails.logger.error "Failed to download file from NeetoForm URL: #{kb.url}, status: #{response.status}"
        []
      end
    rescue => e
      Rails.logger.error "Error downloading NeetoForm file: #{e.message}"
      []
    end
  end
end
