# frozen_string_literal: true

Rails.application.routes.draw do
  get 'qualifications/index'
  get 'qualifications/show'
  get 'qualifications/new'
  get 'qualifications/edit'
  get 'career_types/index'
  get 'career_types/show'
  get 'career_types/new'
  get 'career_types/edit'
  get 'career_types/create'
  get 'career_types/update'
  get 'career_types/destroy'
  get 'profiles/show'
  get 'profiles/edit'
  get 'profiles/update'
  get 'interests/new'
  get 'interests/create'
  resources :plans
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root 'landing_page#home'

  get 'landing_page/product_service', to: 'landing_page#product_service'
  get 'landing_page/pricing', to: 'landing_page#pricing'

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
    get :match, on: :collection
    resources :career_promotions, only: [:create, :destroy]
    resources :career_adjacencies, only: [:create, :destroy]
    resource :bookmark, only: [:create, :destroy]
  end

  resources :industries do
    post :search, on: :collection
  end

  resources :bookmarks, only: [:index]

  resources :interview_questions, only: [:index, :new]
  get "next_interview_question" => "interview_questions#next"
  
  resources :career_types, only: [:index, :new, :create, :edit, :update, :destroy] do
    resources :career_adjacencies, only: [:create, :destroy]
  end
  
  resources :mock_interviews do
    resources :mock_replies, only: [:create]
  end
  
  scope :portfolios, controller: :portfolios  do
    get :introduction
    get :professional
    get :industry_specific
  end

  resources :sfia_skills
  
  resource :profile, only: [:show, :edit, :update] do
    get :edit_skills
    patch :update_skills
    get :edit_password
    patch :update_password
    get :edit_qualifications
    patch :update_qualifications
  end

  resources :jobs

  resources :qualifications do
    collection do
      get 'edit_user_qualifications'
      patch 'update_user_qualifications'
    end
  end

end
