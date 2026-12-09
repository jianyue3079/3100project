Rails.application.routes.draw do
  root "listings#index"
  get "up" => "rails/health#show", as: :rails_health_check
  get "login" => "sessions#new"
  post "login" => "sessions#create"
  delete "logout" => "sessions#destroy"
  resources :listings, only: :show do
    resources :claims, only: :create
  end
  resources :claims, only: :index
  namespace :staff do
    resources :items, except: :destroy
    resources :claims, only: :show do
      member do
        post :approve
        post :reject
        post :collect
      end
    end
  end
end
