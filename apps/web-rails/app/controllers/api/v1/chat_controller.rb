class Api::V1::ChatController < ApplicationController
  # For widget/hosted chat, validate public key + origin whitelist
  before_action :identify_tenant_by_pubkey
  before_action :find_or_create_conversation

  def query
    question = params.require(:question)
    tenant_id = @tenant.slug

    # Save user message
    user_message = @conversation.messages.create!(
      role: 'user',
      content: question,
      citations: {
        user_agent: request.user_agent,
        ip_address: request.remote_ip,
        timestamp: Time.current.iso8601
      }
    )

    # Call FastAPI /query
    ai_base = ENV["AI_BASE_URL"]
    resp = Faraday.post("#{ai_base}/query") do |req|
      req.headers["Content-Type"] = "application/json"
      req.body = { tenant_id: tenant_id, question: question }.to_json
      # Optional: internal service auth header (HMAC)
      # req.headers["X-Internal-Auth"] = ENV["INTERNAL_TOKEN"]
    end

    if resp.success?
      ai_response = JSON.parse(resp.body)

      # Save AI response
      ai_message = @conversation.messages.create!(
        role: 'assistant',
        content: ai_response['answer_html'] || ai_response['answer'] || ai_response['response'] || 'No response generated',
        citations: {
          sources: ai_response['citations'] || ai_response['sources'] || [],
          model: ai_response['model'] || 'unknown',
          processing_time: ai_response['processing_time'] || nil,
          confidence: ai_response['confidence'] || nil,
          timestamp: Time.current.iso8601
        }
      )

      # Return enhanced response with message IDs
      render json: {
        answer: ai_response['answer_html'] || ai_response['answer'] || ai_response['response'],
        sources: ai_response['citations'] || ai_response['sources'] || [],
        conversation_id: @conversation.id,
        message_id: ai_message.id,
        user_message_id: user_message.id
      }
    else
      # Save error message
      error_message = @conversation.messages.create!(
        role: 'assistant',
        content: 'Sorry, I encountered an error processing your request. Please try again.',
        citations: {
          error: true,
          status: resp.status,
          timestamp: Time.current.iso8601
        }
      )

      render json: {
        error: "AI query failed",
        status: resp.status,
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
      tenant_slug = request.env['tenant.slug']
      
      if tenant_slug.present?
        @tenant = Tenant.find_by(slug: tenant_slug, status: 'active')
        
        if @tenant.nil?
          render json: { error: "Tenant not found or inactive" }, status: :not_found
          return
        end
        
        # Verify tenant has at least one active API key
        unless @tenant.api_keys.where(status: 'active').exists?
          render json: { error: "Tenant has no active API keys" }, status: :forbidden
          return
        end
      else
        render json: { error: "No tenant or API key provided" }, status: :unauthorized
        return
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
      conv.source = 'hosted_chat'
      conv.pubkey_used = request.headers["X-NONFAQS-PUBKEY"] || params[:pubkey]
    end
  end
end
