Rails.application.routes.draw do

  get    "/login",   to: "sessions#new",     as: :login
  post   "/login",   to: "sessions#create"
  delete "/logout",  to: "sessions#destroy", as: :logout

  resources :users, only: [:new, :create] do
    collection do
      get  :profile
      patch :profile, to: "users#update_profile"
    end
  end

  resources :books, only: [:index, :show] do
    resources :comments, only: [:create]
  end

  resources :orders, only: [:index, :show]

  resources :transfers, only: [:new, :create]

  namespace :admin do
    resources :users, only: [:index, :destroy]
  end

  namespace :api do
    post   "/login",          to: "auth#login"
    get    "/profile",        to: "auth#profile"
    get    "/books",          to: "books#index"
    get    "/orders",         to: "orders#index"
    get    "/admin/users",    to: "admin/users#index"
    delete "/admin/users/:id",to: "admin/users#destroy", as: :admin_user
    get    "/legacy/export",  to: "legacy#export"
  end

  root "books#index"
end
