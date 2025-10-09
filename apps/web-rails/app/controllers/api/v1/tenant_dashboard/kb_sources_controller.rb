# frozen_string_literal: true

module Api
  module V1
    module TenantDashboard
      class KbSourcesController < BaseController
        # GET /api/v1/tenant/kb_sources
        def index
          kb_sources = @tenant.kb_sources.order(created_at: :desc)
          render json: {
            kb_sources: kb_sources.map { |kb| kb_source_json(kb) }
          }
        end

        # POST /api/v1/tenant/kb_sources
        def create
          kb_source = @tenant.kb_sources.build(kb_source_params)

          if kb_source.save
            # Trigger ingestion job
            IngestKbSourceJob.perform_later(kb_source.id)

            render json: {
              kb_source: kb_source_json(kb_source)
            }, status: :created
          else
            render json: {
              errors: kb_source.errors.full_messages
            }, status: :unprocessable_entity
          end
        end

        # DELETE /api/v1/tenant/kb_sources/:id
        def destroy
          kb_source = @tenant.kb_sources.find(params[:id])
          kb_source.destroy

          render json: { message: 'KB source deleted successfully' }
        rescue ActiveRecord::RecordNotFound
          render json: { error: 'KB source not found' }, status: :not_found
        end

        # POST /api/v1/tenant/kb_sources/:id/ingest
        def ingest
          kb_source = @tenant.kb_sources.find(params[:id])

          # Trigger ingestion job
          IngestKbSourceJob.perform_later(kb_source.id)

          render json: { message: 'Ingestion started' }
        rescue ActiveRecord::RecordNotFound
          render json: { error: 'KB source not found' }, status: :not_found
        end

        private

        def kb_source_params
          params.require(:kb_source).permit(:kind, :url, :filename, :metadata)
        end

        def kb_source_json(kb_source)
          {
            id: kb_source.id,
            kind: kb_source.kind,
            url: kb_source.url,
            filename: kb_source.filename,
            display_name: kb_source.display_name,
            status: kb_source.status,
            last_ingested_at: kb_source.last_ingested_at,
            error: kb_source.error,
            metadata: kb_source.metadata,
            created_at: kb_source.created_at,
            updated_at: kb_source.updated_at
          }
        end
      end
    end
  end
end
