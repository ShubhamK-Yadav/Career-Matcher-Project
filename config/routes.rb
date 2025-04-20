# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root 'landing_page#home'

  get 'landing_page/product_service', to: 'landing_page#product_service'
  get 'landing_page/pricing', to: 'landing_page#pricing'

  resources :plans

  resources :questions, only: [:index, :new, :create] do
    member do
      get :archive
      get :like
      get :dislike
      get :star
    end
    resources :answers, only: [:create, :edit, :update]
  end

  resources :reviews do
    get 'like' => 'reviews#like'
    get 'dislike' => 'reviews#dislike'
    get 'archive' => 'reviews#archive'
    post :sort, on: :collection
  end
  
  get  'users/new_user' => 'users#new_user'
  post 'users/create_user' => 'users#create_new_user'
  
  resources :users, except: [:new, :create]  do
    post :search, on: :collection
  end

  resources :interests, only: [:index, :new, :create]

  get 'reports' => 'reports#index'
  get 'share' => 'features#share'
  post 'share/new' => 'features#new_share'
  get 'fvisit' => 'features#visit'

  resources :careers do
    get :search, on: :collection
  end

  resources :industries do
    post :search, on: :collection
  end

  get 'interview_questions', to: 'interview_questions#index'
  
  get 'interview_questions/show', to: 'interview_questions#show', as: 'interview_question_show'
  get 'interview_questions/next', to: 'interview_questions#next', as: 'interview_question_next'
  get 'interview_questions/start', to: 'interview_questions#start', as: 'interview_questions_start'
  
  get 'guides', to: 'guides#index'

  get 'guides_pre_interview', to: 'guides#guides_pre_interview'
  get 'guides_in_interview', to: 'guides#guides_in_interview'

  resource :profile, only: [:show, :edit, :update]
  
  resources :sfia_skills
  resources :jobs

  resources :certificates, only: [:index, :show] do
    post :search, on: :collection
  end

  resources :practice_projects, only: [:index, :show] do
    post :search, on: :collection
  end
end
