class IngestKbSourceJob < ApplicationJob
  queue_as :default

  def perform(kb_source_id)
    kb = KbSource.find(kb_source_id)
    tenant_slug = kb.tenant.slug

    payload = case kb.kind
      when "url"
        [{ type: "url", tenant_id: tenant_slug, data: kb.url }]
      when "pdf"
        # You’ll need to read the file (from S3 or local) and base64 it
        b64 = Base64.strict_encode64(File.read(kb.filename))
        [{ type: "pdf", tenant_id: tenant_slug, data: b64 }]
      when "md"
        b64 = Base64.strict_encode64(File.read(kb.filename))
        [{ type: "md", tenant_id: tenant_slug, data: b64 }]
      else
        []
      end

    ai_base = ENV.fetch("AI_BASE_URL", "http://localhost:8000")
    puts "Hello"
    puts "ai_base: #{ai_base}|payload: #{payload.to_json}"

    resp = Faraday.post("#{ai_base}/ingest") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = payload.to_json
    end

    if resp.success?
      kb.update!(status: "ready", last_ingested_at: Time.current)
    else
      kb.update!(status: "failed", error: "FastAPI ingest failed: #{resp.status} #{resp.body}")
    end
  rescue => e
    kb&.update!(status: "failed", error: e.message)
    raise
  end
end
