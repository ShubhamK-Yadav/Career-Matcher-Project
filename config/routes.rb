# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root 'landing_page#home'

  get 'landing_page/product_service', to: 'landing_page#product_service'
  get 'landing_page/pricing', to: 'landing_page#pricing'

  resources :questions, only: [:index, :new, :create] do
    resources :answers, only: [:create, :edit, :update]
  end
  
  get  'users/new_user' => 'users#new_user'
  post 'users/create_user' => 'users#create_new_user'
  
  resources :users do
    post :search, on: :collection
  end
end
