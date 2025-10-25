# frozen_string_literal: true

module Api
  module V1
    module Admin
      class PlatformAnalyticsController < BaseController
        before_action :ensure_admin

        # GET /api/v1/admin/platform/analytics
        def show
          date_range = parse_date_range

          analytics_data = {
            overview: platform_overview_stats,
            tenants: tenant_stats,
            conversations: platform_conversation_stats(date_range),
            messages: platform_message_stats(date_range),
            kb_sources: platform_kb_source_stats,
            users: user_stats,
            recent_activity: recent_activity_stats(date_range),
            top_tenants: top_active_tenants(date_range),
            growth_metrics: growth_metrics(date_range)
          }

          render json: analytics_data
        end

        private

        def parse_date_range
          from_date = params[:from_date]&.to_date || 30.days.ago.to_date
          to_date = params[:to_date]&.to_date || Date.current
          from_date..to_date
        end

        def platform_overview_stats
          {
            total_tenants: Tenant.count,
            active_tenants: Tenant.where(status: 'active').count,
            inactive_tenants: Tenant.where(status: 'inactive').count,
            suspended_tenants: Tenant.where(status: 'suspended').count,
            total_conversations: Conversation.count,
            total_messages: Message.count,
            total_kb_sources: KbSource.count,
            total_users: User.count
          }
        end

        def tenant_stats
          {
            by_plan: Tenant.group(:plan).count,
            by_status: Tenant.group(:status).count,
            created_this_month: Tenant.where(created_at: 1.month.ago..Time.current).count,
            created_this_week: Tenant.where(created_at: 1.week.ago..Time.current).count
          }
        end

        def platform_conversation_stats(date_range)
          conversations = Conversation.where(created_at: date_range)

          {
            total: conversations.count,
            by_source: conversations.group(:source).count,
            by_day: conversations.group_by_day(:created_at).count,
            average_per_tenant: conversations.joins(:tenant).group('tenants.id').count.values.sum.to_f / Tenant.count
          }
        end

        def platform_message_stats(date_range)
          messages = Message.joins(:conversation).where(conversations: { created_at: date_range })

          {
            total: messages.count,
            by_role: messages.group(:role).count,
            by_day: messages.group_by_day(:created_at).count,
            average_per_conversation: conversations_count = Conversation.where(created_at: date_range).count
          }
        end

        def platform_kb_source_stats
          {
            total: KbSource.count,
            by_kind: KbSource.group(:kind).count,
            by_status: KbSource.group(:status).count,
            active_sources: KbSource.where(status: 'active').count,
            pending_sources: KbSource.where(status: 'pending').count,
            failed_sources: KbSource.where(status: 'failed').count
          }
        end

        def user_stats
          {
            total: User.count,
            by_role: User.group(:role).count,
            admin_users: User.where(role: 'admin').count,
            tenant_users: User.where(role: 'tenant_user').count,
            users_with_tenants: User.joins(:tenant).count,
            users_without_tenants: User.left_joins(:tenant).where(tenants: { id: nil }).count
          }
        end

        def recent_activity_stats(date_range)
          {
            new_tenants: Tenant.where(created_at: date_range).count,
            new_conversations: Conversation.where(created_at: date_range).count,
            new_messages: Message.joins(:conversation).where(conversations: { created_at: date_range }).count,
            new_kb_sources: KbSource.where(created_at: date_range).count,
            new_users: User.where(created_at: date_range).count
          }
        end

        def top_active_tenants(date_range)
          Tenant.joins(:conversations)
                .where(conversations: { created_at: date_range })
                .group('tenants.id', 'tenants.name', 'tenants.slug')
                .order('COUNT(conversations.id) DESC')
                .limit(5)
                .count
                .map do |(tenant_id, name, slug), count|
                  {
                    id: tenant_id,
                    name: name,
                    slug: slug,
                    conversations_count: count
                  }
                end
        end

        def growth_metrics(date_range)
          current_period = date_range
          previous_period = (date_range.begin - (date_range.end - date_range.begin))..date_range.begin

          {
            tenant_growth: {
              current: Tenant.where(created_at: current_period).count,
              previous: Tenant.where(created_at: previous_period).count
            },
            conversation_growth: {
              current: Conversation.where(created_at: current_period).count,
              previous: Conversation.where(created_at: previous_period).count
            },
            message_growth: {
              current: Message.joins(:conversation).where(conversations: { created_at: current_period }).count,
              previous: Message.joins(:conversation).where(conversations: { created_at: previous_period }).count
            }
          }
        end
      end
    end
  end
end
