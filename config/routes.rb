Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Kezdőoldal (Main képernyőterv)
  root "home#index"
  get "main", to: "home#index", as: :main

  # Bejelentkezés és kijelentkezés (SessionsController)
  get "login", to: "sessions#login", as: :login
  post "login", to: "sessions#create"
  match "logout", to: "sessions#destroy", as: :logout, via: [ :get, :delete ]

  # Felhasználókezelés (regisztráció, profil, elfelejtett jelszó, admin lista)
  get "users", to: "users#index", as: :users
  get "users/new", to: "users#new", as: :new_user
  post "users/create", to: "users#create", as: :register
  get "users/forgotten", to: "users#forgotten", as: :forgotten_password
  post "users/recover", to: "users#recover", as: :recover_password
  get "users/show/:id", to: "users#show", as: :datasheet
  get "users/edit/:id", to: "users#edit", as: :profile
  match "users/update/:id", to: "users#update", as: :update_profile, via: [ :put, :patch ]

  # Adminisztrátori terméklista-kezelés (Product CRUD)
  resources :products, except: [ :show ]

  # Webshop katalógus és kosárba helyezés
  get "webshop", to: "webshop#index", as: :webshop
  post "webshop/add_to_cart", to: "webshop#add_to_cart", as: :add_to_cart

  # Kosár és gyors fizetés
  get "cart", to: "cart#index", as: :cart
  patch "cart/update_quantity/:id", to: "cart#update_quantity", as: :update_cart_quantity
  match "cart/remove/:id", to: "cart#remove_item", as: :remove_cart_item, via: [ :post, :delete ]
  post "cart/checkout", to: "cart#checkout", as: :checkout_cart
  post "cart/abort", to: "cart#abort_order", as: :abort_cart

  # Megrendelés leadása, korábbi megrendeléseim és részletek
  resources :orders, only: [ :index, :new, :create, :show ] do
    patch :update_status, on: :member
  end

  # Receptek blog (teljes CRUD) + kommentek/értékelések
  resources :recipes, except: [ :show ]
  post "recipes/comment", to: "recipes#add_comment", as: :add_recipe_comment
  delete "comments/:id", to: "recipes#destroy_comment", as: :comment
end
