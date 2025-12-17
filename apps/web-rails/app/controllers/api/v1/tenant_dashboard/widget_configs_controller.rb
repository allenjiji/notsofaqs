# frozen_string_literal: true

module Api
  module V1
    module TenantDashboard
      class WidgetConfigsController < BaseController
        # GET /api/v1/tenant/widget_config
        def show
          widget_config = @tenant.widget_config || @tenant.build_widget_config
          render json: {
            widget_config: widget_config_json(widget_config)
          }
        end

        # PUT /api/v1/tenant/widget_config
        def update
          widget_config = @tenant.widget_config || @tenant.build_widget_config

          if widget_config.update(widget_config_params)
            render json: {
              widget_config: widget_config_json(widget_config)
            }
          else
            render json: {
              errors: widget_config.errors.full_messages
            }, status: :unprocessable_entity
          end
        end

        # GET /api/v1/tenant/widget_config/installation
        def installation
          widget_config = @tenant.widget_config || @tenant.build_widget_config
          api_key = @tenant.api_keys.where(status: "active").first

          render json: {
            tenant_slug: @tenant.slug,
            public_key: api_key&.public_key,
            widget_config: widget_config_json(widget_config),
            installation_snippets: {
              modal: modal_installation_snippet(@tenant, api_key, widget_config),
              inline: inline_installation_snippet(@tenant, api_key, widget_config)
            }
          }
        end

        private

        def widget_config_params
          params.require(:widget_config).permit(
            :bubble_text, :position, :primary_color, :secondary_color,
            theme: [ :bg, :text, :primary, :secondary ]
          )
        end

        def widget_config_json(widget_config)
          {
            bubble_text: widget_config.bubble_text,
            position: widget_config.position,
            primary_color: widget_config.primary_color,
            secondary_color: widget_config.secondary_color,
            theme: widget_config.theme
          }
        end

        def modal_installation_snippet(tenant, api_key, widget_config)
          <<~HTML
            <!-- NotSoFAQs Modal Widget -->
            <script src="https://notsofaq.com/widget/v1/widget.js"></script>
            <script>
              NotSoFAQWidget.init({
                tenantSlug: '#{tenant.slug}',
                pubKey: '#{api_key&.public_key}',
                mode: 'modal',
                buttonText: '#{widget_config.bubble_text || 'Ask AI'}',
                position: '#{widget_config.position || 'bottom-right'}',
                primaryColor: '#{widget_config.primary_color || '#4f46e5'}'
              });
            </script>
          HTML
        end

        def inline_installation_snippet(tenant, api_key, widget_config)
          <<~HTML
            <!-- NotSoFAQs Inline Widget -->
            <div id="notsofaq-widget"></div>
            <script src="https://notsofaq.com/widget/v1/widget.js"></script>
            <script>
              NotSoFAQWidget.init({
                tenantSlug: '#{tenant.slug}',
                pubKey: '#{api_key&.public_key}',
                mode: 'inline',
                containerId: 'notsofaq-widget',
                primaryColor: '#{widget_config.primary_color || '#4f46e5'}'
              });
            </script>
          HTML
        end
      end
    end
  end
end
