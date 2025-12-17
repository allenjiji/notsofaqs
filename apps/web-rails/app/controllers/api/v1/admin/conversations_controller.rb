# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ConversationsController < BaseController
        before_action :set_tenant
        before_action :set_conversation, only: [ :show, :destroy ]

        # GET /api/v1/admin/tenants/:tenant_id/conversations
        def index
          @conversations = @tenant.conversations
                                 .includes(:messages)
                                 .order(created_at: :desc)
                                 .page(params[:page])
                                 .per(params[:per_page] || 20)

          # Apply filters
          @conversations = @conversations.where(source: params[:source]) if params[:source].present?
          @conversations = @conversations.where("created_at >= ?", params[:from_date]) if params[:from_date].present?
          @conversations = @conversations.where("created_at <= ?", params[:to_date]) if params[:to_date].present?

          render json: {
            conversations: @conversations.map(&method(:conversation_json)),
            pagination: {
              current_page: @conversations.current_page,
              total_pages: @conversations.total_pages,
              total_count: @conversations.total_count,
              per_page: @conversations.limit_value
            }
          }
        end

        # GET /api/v1/admin/tenants/:tenant_id/conversations/:id
        def show
          render json: {
            conversation: conversation_json(@conversation),
            messages: @conversation.messages.order(:created_at).map(&method(:message_json))
          }
        end

        # DELETE /api/v1/admin/tenants/:tenant_id/conversations/:id
        def destroy
          @conversation.destroy!
          head :no_content
        end

        # GET /api/v1/admin/tenants/:tenant_id/conversations/export
        def export
          conversations = @tenant.conversations
                                .includes(:messages)
                                .order(created_at: :desc)

          # Apply same filters as index
          conversations = conversations.where(source: params[:source]) if params[:source].present?
          conversations = conversations.where("created_at >= ?", params[:from_date]) if params[:from_date].present?
          conversations = conversations.where("created_at <= ?", params[:to_date]) if params[:to_date].present?

          csv_data = generate_csv(conversations)

          send_data csv_data,
                    filename: "conversations_#{@tenant.slug}_#{Date.current.strftime('%Y%m%d')}.csv",
                    type: "text/csv"
        end

        private

        def set_tenant
          if current_user.admin?
            @tenant = Tenant.find(params[:tenant_id])
          else
            @tenant = current_user.tenants.find_by(id: params[:tenant_id])
            unless @tenant
              render json: { error: "Forbidden" }, status: :forbidden
            end
          end
        end

        def set_conversation
          @conversation = @tenant.conversations.find(params[:id])
        end

        def conversation_json(conversation)
          {
            id: conversation.id,
            source: conversation.source,
            user_session_id: conversation.user_session_id,
            pubkey_used: conversation.pubkey_used,
            messages_count: conversation.messages.count,
            created_at: conversation.created_at,
            updated_at: conversation.updated_at,
            last_message_at: conversation.messages.maximum(:created_at)
          }
        end

        def message_json(message)
          {
            id: message.id,
            role: message.role,
            content: message.content,
            citations: message.citations,
            created_at: message.created_at
          }
        end

        def generate_csv(conversations)
          require "csv"

          CSV.generate do |csv|
            csv << [ "Conversation ID", "Source", "Session ID", "Messages Count", "Created At", "Last Message At" ]

            conversations.each do |conversation|
              csv << [
                conversation.id,
                conversation.source,
                conversation.user_session_id,
                conversation.messages.count,
                conversation.created_at,
                conversation.messages.maximum(:created_at)
              ]
            end
          end
        end
      end
    end
  end
end
