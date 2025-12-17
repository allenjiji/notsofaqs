# frozen_string_literal: true

module Api
  module V1
    module Admin
      class ApiKeysController < BaseController
        before_action :set_tenant
        before_action :set_api_key, only: [ :show, :update, :destroy ]

        # GET /api/v1/admin/tenants/:tenant_id/api_keys
        def index
          @api_keys = @tenant.api_keys.order(created_at: :desc)

          render json: {
            api_keys: @api_keys.map(&method(:api_key_json))
          }
        end

        # GET /api/v1/admin/tenants/:tenant_id/api_keys/:id
        def show
          render json: api_key_json(@api_key)
        end

        # POST /api/v1/admin/tenants/:tenant_id/api_keys
        def create
          @api_key = @tenant.api_keys.build(api_key_params)
          @api_key.public_key = "pub_#{@tenant.slug}_#{SecureRandom.hex(8)}"
          @api_key.secret_digest = BCrypt::Password.create(SecureRandom.hex(16))
          @api_key.status = "active"

          if @api_key.save
            render json: api_key_json(@api_key), status: :created
          else
            render json: { errors: @api_key.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # PATCH/PUT /api/v1/admin/tenants/:tenant_id/api_keys/:id
        def update
          if @api_key.update(api_key_params)
            render json: api_key_json(@api_key)
          else
            render json: { errors: @api_key.errors.full_messages }, status: :unprocessable_entity
          end
        end

        # DELETE /api/v1/admin/tenants/:tenant_id/api_keys/:id
        def destroy
          @api_key.destroy!
          head :no_content
        end

        # POST /api/v1/admin/tenants/:tenant_id/api_keys/:id/regenerate
        def regenerate
          @api_key.secret_digest = BCrypt::Password.create(SecureRandom.hex(16))
          @api_key.last_used_at = nil

          if @api_key.save
            render json: api_key_json(@api_key)
          else
            render json: { errors: @api_key.errors.full_messages }, status: :unprocessable_entity
          end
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

        def set_api_key
          @api_key = @tenant.api_keys.find(params[:id])
        end

        def api_key_params
          params.require(:api_key).permit(:status)
        end

        def api_key_json(api_key)
          {
            id: api_key.id,
            public_key: api_key.public_key,
            status: api_key.status,
            last_used_at: api_key.last_used_at,
            created_at: api_key.created_at,
            updated_at: api_key.updated_at
          }
        end
      end
    end
  end
end
