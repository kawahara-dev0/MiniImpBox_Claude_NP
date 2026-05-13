Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "suggestions#new"

  resources :suggestions, only: [:create] do
    collection { get :complete }
  end

  namespace :admin do
    get    "login",  to: "sessions#new",     as: :login
    post   "login",  to: "sessions#create"
    delete "logout", to: "sessions#destroy", as: :logout

    resources :suggestions, only: [:index, :show, :update]
  end
end
