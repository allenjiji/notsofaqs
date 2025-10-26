# frozen_string_literal: true

module Api
  module V1
    module TenantDashboard
      class SessionsController < BaseController
        def index
          # Get all conversations for the current tenant
          conversations = @tenant.conversations
                                .includes(:messages)
                                .order(created_at: :desc)
                                .limit(100) # Limit to prevent performance issues

          sessions_data = conversations.map do |conversation|
            {
              id: conversation.id,
              created_at: conversation.created_at.iso8601,
              updated_at: conversation.updated_at.iso8601,
              message_count: conversation.messages.count
            }
          end

          render json: { sessions: sessions_data }
        end

        def show
          conversation = @tenant.conversations.find(params[:id])
          
          # Get messages for this conversation, ordered by creation time
          messages = conversation.messages.order(:created_at)
          
          messages_data = messages.map do |message|
            {
              id: message.id,
              role: message.role,
              content: message.content,
              created_at: message.created_at.iso8601
            }
          end

          render json: { messages: messages_data }
        end
      end
    end
  end
end
