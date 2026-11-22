Rails.application.routes.draw do
  scope "api/v1" do
    devise_for :vendors, controllers: {
      sessions: "vendors/sessions",
      registrations: "vendors/registrations"
    }
    get "/vendors/me", to: "vendors#me"
    devise_for :customers, controllers: {
      sessions: "customers/sessions",
      registrations: "customers/registrations"
    }
    get "/customers/me", to: "customers#me"
    resources :shops, only: [ :index, :show, :create, :update, :destroy ]
    resources :categories, only: [ :index, :show ]
    resources :products, only: [ :create, :index ]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "home#index"
end
