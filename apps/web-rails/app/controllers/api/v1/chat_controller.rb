class Api::V1::ChatController < ApplicationController
  # For widget/hosted chat, validate public key + origin whitelist
  before_action :identify_tenant_by_pubkey
  before_action :find_or_create_conversation

  MAX_QUESTION_LENGTH = 2000

  def query
    question = params.require(:question).to_s.strip

    if question.empty?
      return render json: { error: "Question must not be blank" }, status: :unprocessable_entity
    end

    if question.length > MAX_QUESTION_LENGTH
      return render json: {
        error: "Question must be at most #{MAX_QUESTION_LENGTH} characters"
      }, status: :unprocessable_entity
    end

    # Only the timestamp is retained. The IP address and user agent used to be
    # written here under the "citations" key: that is end-user personal data,
    # stored indefinitely, in a column whose name gives no hint it is there,
    # and it is not needed to answer a question.
    user_message = @conversation.messages.create!(
      role: "user",
      content: question,
      citations: { timestamp: Time.current.iso8601 }
    )

    begin
      resp = AiClient.query(tenant_id: @tenant.slug, question: question)
    rescue AiClient::ConfigurationError => e
      Rails.logger.error "AI service misconfigured: #{e.message}"
      return render json: { error: "Service unavailable" }, status: :service_unavailable
    rescue AiClient::RequestError => e
      Rails.logger.error "AI service request failed: #{e.message}"
      return render json: { error: "Service unavailable" }, status: :bad_gateway
    end

    if resp.success?
      ai_response = JSON.parse(resp.body)

      # Save AI response
      ai_message = @conversation.messages.create!(
        role: "assistant",
        content: ai_response["answer_html"] || ai_response["answer"] || ai_response["response"] || "No response generated",
        citations: {
          sources: ai_response["citations"] || ai_response["sources"] || [],
          model: ai_response["model"] || "unknown",
          processing_time: ai_response["processing_time"] || nil,
          confidence: ai_response["confidence"] || nil,
          timestamp: Time.current.iso8601
        }
      )

      # Return enhanced response with message IDs
      render json: {
        answer: ai_response["answer_html"] || ai_response["answer"] || ai_response["response"],
        sources: ai_response["citations"] || ai_response["sources"] || [],
        conversation_id: @conversation.id,
        message_id: ai_message.id,
        user_message_id: user_message.id
      }
    else
      # Save error message
      error_message = @conversation.messages.create!(
        role: "assistant",
        content: "Sorry, I encountered an error processing your request. Please try again.",
        citations: {
          error: true,
          status: resp.status,
          timestamp: Time.current.iso8601
        }
      )

      render json: {
        error: "AI query failed",
        conversation_id: @conversation.id,
        message_id: error_message.id,
        user_message_id: user_message.id
      }, status: :bad_gateway
    end
  end

  def conversation
    session_id = params[:session_id]
    @conversation = @tenant.conversations.find_by(user_session_id: session_id)

    if @conversation
      messages = @conversation.messages.order(:created_at).map do |msg|
        {
          id: msg.id,
          role: msg.role,
          content: msg.content,
          created_at: msg.created_at,
          citations: msg.citations
        }
      end

      render json: {
        conversation_id: @conversation.id,
        session_id: @conversation.user_session_id,
        messages: messages,
        created_at: @conversation.created_at,
        updated_at: @conversation.updated_at
      }
    else
      render json: { error: "Conversation not found" }, status: :not_found
    end
  end

  private

  def identify_tenant_by_pubkey
    pub = request.headers["X-NONFAQS-PUBKEY"] || params[:pubkey]

    # Try to find API key by public key
    api_key = ApiKey.find_by(public_key: pub)

    if api_key
      @tenant = api_key.tenant
    else
      # Fallback: resolve tenant from subdomain for hosted chat
      tenant_slug = request.env["tenant.slug"]

      if tenant_slug.present?
        @tenant = Tenant.find_by(slug: tenant_slug, status: "active")

        if @tenant.nil?
          render json: { error: "Tenant not found or inactive" }, status: :not_found
          return
        end

        # Verify tenant has at least one active API key
        unless @tenant.api_keys.where(status: "active").exists?
          render json: { error: "Tenant has no active API keys" }, status: :forbidden
          nil
        end
      else
        render json: { error: "No tenant or API key provided" }, status: :unauthorized
        nil
      end
    end

    # Optional: enforce domain whitelist in production
    # origin = request.headers["Origin"]
    # allowed = Array(@tenant.domain_whitelist).any? { |d| origin&.include?(d) }
    # render json: { error: "Origin not allowed" }, status: :forbidden unless allowed
  end

  def find_or_create_conversation
    # Use session ID or create a new conversation
    session_id = params[:session_id] || request.headers["X-Session-ID"] || SecureRandom.uuid

    @conversation = @tenant.conversations.find_or_create_by(user_session_id: session_id) do |conv|
      conv.source = "hosted_chat"
      conv.pubkey_used = request.headers["X-NONFAQS-PUBKEY"] || params[:pubkey]
    end
  end
end
