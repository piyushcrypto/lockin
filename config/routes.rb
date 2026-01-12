Rails.application.routes.draw do
  # Devise routes with custom controllers
  devise_for :users, controllers: {
    sessions: "users/sessions",
    registrations: "users/registrations",
    passwords: "users/passwords"
  }

  # Landing page (unauthenticated root)
  unauthenticated do
    root "pages#landing", as: :unauthenticated_root
  end

  # Dashboard (authenticated root)
  authenticated :user do
    root "trips#index", as: :authenticated_root
  end

  # Default root
  root "pages#landing"

  # Trips
  resources :trips do
    member do
      get :manage
    end
    resources :join_requests, only: [:create]
    
    # Trip Chat
    get :chat, to: "messages#index", as: :chat
    resources :messages, only: [:create]
  end

  # Join Requests (accept/reject actions)
  resources :join_requests, only: [:destroy] do
    member do
      patch :accept
      patch :reject
    end
  end

  # Profiles
  resources :profiles, only: [:show, :edit, :update], param: :username do
    member do
      get :settings
    end
  end

  # User Dashboard
  namespace :dashboard do
    get :my_trips, to: "/dashboard#my_trips"
    get :applications, to: "/dashboard#applications"
    get :inbox, to: "/dashboard#inbox"
  end

  # Profile Completion
  get "complete-profile", to: "profile_completion#show", as: :complete_profile
  patch "complete-profile", to: "profile_completion#update"
  post "complete-profile/send-mobile-otp", to: "profile_completion#send_mobile_otp", as: :send_mobile_otp
  post "complete-profile/verify-mobile-otp", to: "profile_completion#verify_mobile_otp", as: :verify_mobile_otp
  post "complete-profile/send-email-otp", to: "profile_completion#send_email_otp", as: :send_email_otp
  post "complete-profile/verify-email-otp", to: "profile_completion#verify_email_otp", as: :verify_email_otp

  # Static pages
  get "about", to: "pages#about"
  get "how_it_works", to: "pages#how_it_works"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
