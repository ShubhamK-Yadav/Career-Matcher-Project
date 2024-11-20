# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root 'landing_page#home'

  get 'landing_page/product_service', to: 'landing_page#product_service'
  get 'landing_page/pricing', to: 'landing_page#pricing'

  resources :questions, only: [:index, :new, :create] do
    resources :answers, only: [:new, :create]
  end
  
  get 'users/', to: 'users#index'
  resources :users
end
