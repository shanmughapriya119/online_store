# config/routes.rb
require 'sidekiq/web'

Rails.application.routes.draw do
  devise_for :users, controllers: { 
    omniauth_callbacks: 'users/omniauth_callbacks'
  }

  mount Sidekiq::Web => '/sidekiq'

  root 'products#index'
  
  resources :products, only: [:index, :show]
  resources :cart_items, only: [:index, :create, :update, :destroy]
  resources :orders, only: [:index, :new, :create, :show, :destroy]

  # Email-based MFA routes
  get 'mfa/verification', to: 'mfa#verification'
  post 'mfa/verify', to: 'mfa#verify'
  post 'mfa/resend_code', to: 'mfa#resend_code'

  # Health check
  get 'up', to: 'rails/health#show', as: :rails_health_check
end