# frozen_string_literal: true

class NeetoFormWebhookService
  def initialize(tenant, webhook_data)
    @tenant = tenant
    @webhook_data = webhook_data
    @kb_sources_created = []
    @errors = []
  end

  # Class method to resolve tenant from webhook data
  def self.resolve_tenant(webhook_data)
    # Try to get tenant by tenant_id first (preferred method)
    if webhook_data[:tenant_id].present?
      tenant = Tenant.find_by(id: webhook_data[:tenant_id])
      if tenant
        Rails.logger.info "NeetoForm webhook: Resolved tenant by ID #{webhook_data[:tenant_id]}"
        return tenant
      else
        Rails.logger.warn "NeetoForm webhook: Tenant ID #{webhook_data[:tenant_id]} not found"
      end
    end

    # Fall back to email-based lookup (backward compatibility)
    if webhook_data[:email].present?
      user = User.find_by(email: webhook_data[:email])
      if user&.tenants&.first
        Rails.logger.info "NeetoForm webhook: Resolved tenant by email #{webhook_data[:email]}"
        return user.tenants.first
      else
        Rails.logger.warn "NeetoForm webhook: No tenant found for email #{webhook_data[:email]}"
      end
    end

    Rails.logger.error "NeetoForm webhook: Could not resolve tenant from webhook data"
    nil
  end

  def process
    begin
      answers = @webhook_data[:answers]
      return { success: false, errors: [ "No answers found in webhook data" ] } if answers.blank?

      # Process URLs
      process_urls(answers[:text_input]) if answers[:text_input]

      # Process file uploads
      process_file_uploads(answers[:file_upload2]) if answers[:file_upload2]

      # Process text content (if present)
      process_text_content(answers[:text_content]) if answers[:text_content]

      # Process any other text fields that might contain content
      process_other_text_fields(answers)

      {
        success: @errors.empty?,
        kb_sources_created: @kb_sources_created,
        errors: @errors
      }
    rescue => e
      Rails.logger.error "NeetoFormWebhookService error: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      {
        success: false,
        kb_sources_created: @kb_sources_created,
        errors: [ e.message ]
      }
    end
  end

  private

  def process_urls(url_data)
    return unless url_data && url_data[:value].present?

    urls = url_data[:value].split(",").map(&:strip).reject(&:blank?)

    urls.each do |url|
      next unless valid_url?(url)

      begin
        kb_source = @tenant.kb_sources.create!(
          kind: "url",
          url: url,
          status: "pending",
          metadata: {
            source: "neetoform",
            submission_id: @webhook_data[:id],
            submitted_at: @webhook_data[:submitted_at],
            field_name: url_data[:field]
          }
        )

        @kb_sources_created << kb_source
        trigger_ingestion(kb_source)
      rescue => e
        @errors << "Failed to create URL KB source for #{url}: #{e.message}"
      end
    end
  end

  def process_file_uploads(file_data)
    return unless file_data && file_data[:value] && file_data[:value][:files]

    files = file_data[:value][:files]

    files.each do |file|
      begin
        # Determine file type based on extension
        file_type = determine_file_type(file[:name])
        next unless file_type

        kb_source = @tenant.kb_sources.create!(
          kind: file_type,
          url: file[:url], # Store the NeetoForm file URL
          status: "pending",
          metadata: {
            source: "neetoform",
            submission_id: @webhook_data[:id],
            submitted_at: @webhook_data[:submitted_at],
            field_name: file_data[:field],
            file_name: file[:name],
            file_size: file[:size],
            signed_id: file[:signed_id]
          }
        )

        @kb_sources_created << kb_source
        trigger_ingestion(kb_source)
      rescue => e
        @errors << "Failed to create file KB source for #{file[:name]}: #{e.message}"
      end
    end
  end

  def process_text_content(text_data)
    return unless text_data && text_data[:value].present?

    begin
      kb_source = @tenant.kb_sources.create!(
        kind: "markdown",
        status: "pending",
        metadata: {
          source: "neetoform",
          submission_id: @webhook_data[:id],
          submitted_at: @webhook_data[:submitted_at],
          field_name: text_data[:field],
          content: text_data[:value]
        }
      )

      @kb_sources_created << kb_source
      trigger_ingestion(kb_source)
    rescue => e
      @errors << "Failed to create text KB source: #{e.message}"
    end
  end

  def process_other_text_fields(answers)
    # Look for any other text fields that might contain content
    answers.each do |key, value|
      next if [ :text_input, :file_upload2, :text_content, :unique_id ].include?(key)
      next unless value.is_a?(Hash) && value[:type] == "text_input" && value[:value].present?

      # Skip if it looks like a URL field
      next if value[:value].match?(/^https?:\/\//)

      begin
        kb_source = @tenant.kb_sources.create!(
          kind: "markdown",
          status: "pending",
          metadata: {
            source: "neetoform",
            submission_id: @webhook_data[:id],
            submitted_at: @webhook_data[:submitted_at],
            field_name: value[:field],
            content: value[:value]
          }
        )

        @kb_sources_created << kb_source
        trigger_ingestion(kb_source)
      rescue => e
        @errors << "Failed to create text KB source from #{key}: #{e.message}"
      end
    end
  end

  def determine_file_type(filename)
    extension = File.extname(filename).downcase
    case extension
    when ".pdf"
      "pdf"
    when ".md", ".markdown"
      "markdown"
    when ".txt"
      "markdown"
    else
      # Default to markdown for unknown text files
      "markdown"
    end
  end

  def valid_url?(url)
    uri = URI.parse(url)
    uri.is_a?(URI::HTTP) || uri.is_a?(URI::HTTPS)
  rescue URI::InvalidURIError
    false
  end

  def trigger_ingestion(kb_source)
    # Trigger the ingestion job
    IngestKbSourceJob.perform_later(kb_source.id)
  end
end
