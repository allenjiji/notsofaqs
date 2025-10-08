# frozen_string_literal: true

module Api
  module V1
    module TenantDashboard
      class DashboardController < BaseController
        # GET /api/v1/tenant/dashboard
        def show
          render json: {
            tenant: tenant_json(@tenant),
            stats: {
              kb_sources_count: @tenant.kb_sources.count,
              conversations_count: @tenant.conversations.count,
              messages_count: @tenant.conversations.joins(:messages).count,
              api_keys_count: @tenant.api_keys.where(status: 'active').count
            },
            recent_conversations: recent_conversations_json,
            widget_config: widget_config_json(@tenant.widget_config)
          }
        end

        private

        def tenant_json(tenant)
          {
            id: tenant.id,
            slug: tenant.slug,
            name: tenant.name,
            plan: tenant.plan,
            status: tenant.status,
            primary_color: tenant.primary_color,
            logo_url: tenant.logo_url,
            domain_whitelist: tenant.domain_whitelist,
            created_at: tenant.created_at,
            updated_at: tenant.updated_at
          }
        end

        def widget_config_json(widget_config)
          return nil unless widget_config

          {
            bubble_text: widget_config.bubble_text,
            position: widget_config.position,
            primary_color: widget_config.primary_color,
            secondary_color: widget_config.secondary_color,
            theme: widget_config.theme
          }
        end

        def recent_conversations_json
          @tenant.conversations
                 .includes(:messages)
                 .order(created_at: :desc)
                 .limit(5)
                 .map do |conversation|
            {
              id: conversation.id,
              created_at: conversation.created_at,
              updated_at: conversation.updated_at,
              messages_count: conversation.messages.count,
              last_message: conversation.messages.last&.content
            }
          end
        end
      end
    end
  end
end
