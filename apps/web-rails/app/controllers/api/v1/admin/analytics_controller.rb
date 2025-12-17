# frozen_string_literal: true

module Api
  module V1
    module Admin
      class AnalyticsController < BaseController
        before_action :set_tenant

        # GET /api/v1/admin/tenants/:tenant_id/analytics/dashboard
        def dashboard
          date_range = parse_date_range

          analytics_data = {
            overview: overview_stats(date_range),
            conversations: conversation_stats(date_range),
            messages: message_stats(date_range),
            top_questions: top_questions(date_range),
            sources: source_stats(date_range),
            daily_activity: daily_activity(date_range)
          }

          render json: analytics_data
        end

        # GET /api/v1/admin/tenants/:tenant_id/analytics/conversations
        def conversations
          date_range = parse_date_range

          render json: {
            total: @tenant.conversations.where(created_at: date_range).count,
            by_source: conversation_by_source(date_range),
            by_day: conversation_by_day(date_range),
            average_messages_per_conversation: average_messages_per_conversation(date_range)
          }
        end

        # GET /api/v1/admin/tenants/:tenant_id/analytics/messages
        def messages
          date_range = parse_date_range

          render json: {
            total: @tenant.conversations.joins(:messages).where(created_at: date_range).count,
            by_role: messages_by_role(date_range),
            by_day: messages_by_day(date_range)
          }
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

        def parse_date_range
          from_date = params[:from_date]&.to_date || 30.days.ago
          to_date = params[:to_date]&.to_date || Date.current
          from_date..to_date
        end

        def overview_stats(date_range)
          conversations = @tenant.conversations.where(created_at: date_range)
          messages = @tenant.conversations.joins(:messages).where(created_at: date_range)

          {
            total_conversations: conversations.count,
            total_messages: messages.count,
            active_sources: @tenant.kb_sources.where(status: "active").count,
            avg_messages_per_conversation: conversations.count > 0 ? (messages.count.to_f / conversations.count).round(2) : 0
          }
        end

        def conversation_stats(date_range)
          conversations = @tenant.conversations.where(created_at: date_range)

          {
            total: conversations.count,
            by_source: conversations.group(:source).count,
            by_day: conversations.group_by_day(:created_at).count
          }
        end

        def message_stats(date_range)
          messages = Message.joins(:conversation)
                           .where(conversations: { tenant_id: @tenant.id, created_at: date_range })

          {
            total: messages.count,
            by_role: messages.group(:role).count,
            by_day: messages.group_by_day(:created_at).count
          }
        end

        def top_questions(date_range)
          Message.joins(:conversation)
                 .where(conversations: { tenant_id: @tenant.id, created_at: date_range })
                 .where(role: "user")
                 .group(:content)
                 .order(Arel.sql("count(*) DESC"))
                 .limit(10)
                 .count
                 .map { |content, count| { question: content, count: count } }
        end

        def source_stats(date_range)
          @tenant.kb_sources.map do |source|
            {
              id: source.id,
              kind: source.kind,
              url: source.url,
              status: source.status,
              last_ingested_at: source.last_ingested_at,
              conversations_count: source.tenant.conversations.where(created_at: date_range).count
            }
          end
        end

        def daily_activity(date_range)
          @tenant.conversations
                 .where(created_at: date_range)
                 .group_by_day(:created_at)
                 .count
        end

        def conversation_by_source(date_range)
          @tenant.conversations
                 .where(created_at: date_range)
                 .group(:source)
                 .count
        end

        def conversation_by_day(date_range)
          @tenant.conversations
                 .where(created_at: date_range)
                 .group_by_day(:created_at)
                 .count
        end

        def average_messages_per_conversation(date_range)
          conversations = @tenant.conversations.where(created_at: date_range)
          return 0 if conversations.empty?

          total_messages = conversations.joins(:messages).count
          (total_messages.to_f / conversations.count).round(2)
        end

        def messages_by_role(date_range)
          Message.joins(:conversation)
                 .where(conversations: { tenant_id: @tenant.id, created_at: date_range })
                 .group(:role)
                 .count
        end

        def messages_by_day(date_range)
          Message.joins(:conversation)
                 .where(conversations: { tenant_id: @tenant.id, created_at: date_range })
                 .group_by_day(:created_at)
                 .count
        end
      end
    end
  end
end
