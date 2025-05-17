# frozen_string_literal: true

Rails.application.routes.draw do
  get 'errors/not_found'
  # get 'tool_and_technique/index'
  # get 'tool_and_technique/show'
  # get 'tool_and_technique/edit'
  # get 'tool_and_technique/new'
  get 'tool_and_techniques/view', to: 'tool_and_techniques#user_tools'
  resources :tool_and_techniques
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
  devise_for :users, controllers: { registrations: 'registrations' }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  root 'landing_page#home'

  get 'landing_page/product_service', to: 'landing_page#product_service'
  get 'landing_page/pricing', to: 'landing_page#pricing'

  resources :questions, only: [:index, :new, :create] do
    member do
      get :archive
      get :like
      get :dislike
      patch :star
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
    get :what_if_match, on: :collection
    get :graph, on: :collection
    get :potential_career_match, on: :collection
    resources :career_promotions, only: [:create, :destroy]
    resources :career_adjacencies, only: [:create, :destroy]
    resource :bookmark, only: [:create, :destroy]
  end

  resources :industries do
    post :search, on: :collection
  end
  resources :tool_and_techniques do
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
  resources :bookmarks, only: [:index]

  
  resources :career_types, only: [:index, :new, :create, :show, :edit, :update, :destroy] do
    resources :career_adjacencies, only: [:create, :destroy]
  end
  
  resources :mock_interviews do
    resources :mock_replies, only: [:create]
  end
  
  scope :portfolios, controller: :portfolios  do
    get '/', action: :index, as: :portfolios
    get :introduction
    get :professional
    get :industry_specific
  end

  resources :sfia_skills

  resource :profile, only: [:show, :edit, :update] do
    get :edit_skills
    patch :update_skills
    get :edit_qualifications
    patch :update_qualifications
    get :edit_password
    patch :update_password
    get :become_paid
    get :become_free
  end

  resources :jobs

  resources :certificates do
    post :search, on: :collection
  end

  resources :practice_projects do
    post :search, on: :collection
  end

  resources :qualifications

  get 'career_skills', to: 'users#career_skills'
  get 'career_histories', to: 'users#career_histories'
end
