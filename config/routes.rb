Rails.application.routes.draw do  
  root to: "home#index"

  # Customer login
  devise_for :customers, controllers: {
    sessions: 'customers/sessions',
    registrations: 'customers/registrations'
  }

  # Admin login (URL will be /admins)
 devise_for :admin_users,
  path: "admins",
  controllers: {
    sessions: "admins/sessions"
  }

  # Admin section (URL will be /admins/...)
  namespace :admin, path: "admins" do
    root to: "dashboard#index"

    resources :products
    resources :categories
    resources :orders
  end

  # Customer section
  resources :products, only: [:index, :show]
  resources :cart_items, only: [:create, :destroy]
  resource :cart, only: [:show]
  resources :orders, only: [:index, :show]
  resources :invoices, only: [:index, :show]
  resource :checkout, only: [:new, :create]
  
  # Stripe Webhook
  post '/webhooks/stripe', to: 'webhooks#stripe'

end