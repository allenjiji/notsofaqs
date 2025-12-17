# frozen_string_literal: true

module Api
  module V1
    module Admin
      class TenantsController < BaseController
        before_action :set_tenant, only: [ :show, :update, :destroy ]
        before_action :ensure_admin, only: [ :index, :create, :destroy ]

        # GET /api/v1/admin/tenants
        def index
          @tenants = Tenant.includes(:api_keys, :widget_config, :kb_sources)
                          .order(created_at: :desc)
                          .page(params[:page])
                          .per(params[:per_page] || 20)

          render json: {
            tenants: @tenants.map(&method(:tenant_json)),
            pagination: {
              current_page: @tenants.current_page,
              total_pages: @tenants.total_pages,
              total_count: @tenants.total_count,
              per_page: @tenants.limit_value
            }
          }
        end

        # GET /api/v1/admin/tenants/:id
        def show
          render json: tenant_json(@tenant)
        end

        # POST /api/v1/admin/tenants
        def create
          @tenant = Tenant.new(tenant_params)

          if @tenant.save
            # Create default API key
            @tenant.api_keys.create!(
              public_key: "pub_#{@tenant.slug}_#{SecureRandom.hex(8)}",
              secret_digest: BCrypt::Password.create(SecureRandom.hex(16)),
              status: "active"
            )

            # Create default widget config
            @tenant.create_widget_config!(
              bubble_text: "Ask AI",
              position: "right",
              primary_color: "#3b82f6"
            )

            render json: tenant_json(@tenant), status: :created
          else
            render json: { errors: @tenant.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # PATCH/PUT /api/v1/admin/tenants/:id
        def update
          if @tenant.update(tenant_params)
            render json: tenant_json(@tenant)
          else
            render json: { errors: @tenant.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # DELETE /api/v1/admin/tenants/:id
        def destroy
          @tenant.destroy!
          head :no_content
        end

        # GET /api/v1/admin/tenants/:id/validate_slug
        def validate_slug
          slug = params[:slug]
          existing_tenant = Tenant.find_by(slug: slug)

          if existing_tenant && existing_tenant.id != params[:id].to_i
            render json: { available: false, message: "Slug is already taken" }
          else
            render json: { available: true, message: "Slug is available" }
          end
        end

        private

        def set_tenant
          if current_user.admin?
            @tenant = Tenant.find(params[:id])
          else
            @tenant = current_user.tenants.find_by(id: params[:id])
            unless @tenant
              render json: { error: "Forbidden" }, status: :forbidden
            end
          end
        end

        def tenant_params
          params.require(:tenant).permit(
            :slug, :name, :plan, :status, :primary_color, :logo_url,
            domain_whitelist: []
          )
        end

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
            updated_at: tenant.updated_at,
            api_keys_count: tenant.api_keys.count,
            kb_sources_count: tenant.kb_sources.count,
            conversations_count: tenant.conversations.count,
            widget_config: tenant.widget_config&.as_json(only: [ :bubble_text, :position, :primary_color, :secondary_color, :theme ])
          }
        end
      end
    end
  end
end
