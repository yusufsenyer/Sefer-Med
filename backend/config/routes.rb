Rails.application.routes.draw do
  # Legacy route — frontend POST /api/analyze-article çağırır
  post "api/analyze-article", to: "api/v1/analyses#create"

  namespace :api do
    namespace :v1 do
      resources :analyses, only: [ :create, :show, :index ]

      resources :datasets, only: [ :show ] do
        collection do
          post :manual_upload
          post :generate_from_article
        end
      end

      resources :synthetic_sessions, only: [ :create, :show ] do
        member do
          post :messages
          post :finalize
        end
      end
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
end
