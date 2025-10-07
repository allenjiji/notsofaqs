Rails.application.routes.draw do

  namespace :api do
    namespace :v1 do
      resources :kb_sources, only: [:index, :create, :destroy] do
        post :ingest, on: :member
      end

      resource  :widget_config, only: [:show, :update]
      post "chat/query", to: "chat#query"
    end
  end
end
