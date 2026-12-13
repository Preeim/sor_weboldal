Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Főoldal (Main képernyőterv)
  root "home#index"
  get "main", to: "home#index", as: :main

  # Bejelentkezés és kijelentkezés (SessionsController - Pluto minta)
  get "login", to: "sessions#login", as: :login
  post "login", to: "sessions#create"
  match "logout", to: "sessions#destroy", as: :logout, via: [ :get, :delete ]

  # Felhasználókezelés: regisztráció, profil megtekintés/szerkesztés, elfelejtett jelszó
  get "users", to: "users#index", as: :users
  get "users/new", to: "users#new", as: :new_user
  post "users/create", to: "users#create", as: :register
  get "users/forgotten", to: "users#forgotten", as: :forgotten_password
  post "users/recover", to: "users#recover", as: :recover_password
  get "users/show/:id", to: "users#show", as: :datasheet
  get "users/edit/:id", to: "users#edit", as: :profile
  match "users/update/:id", to: "users#update", as: :update_profile, via: [ :put, :patch ]

  # Receptek blog és Új recept felvitele (Recept Blog és Recept Post képernyőtervek)
  get "recipes", to: "recipes#index", as: :recipes
  get "recipes/new", to: "recipes#new", as: :new_recipe
  post "recipes", to: "recipes#create"
  post "recipes/comment", to: "recipes#add_comment", as: :add_recipe_comment

  # Webshop katalógus (Webshop képernyőterv)
  get "webshop", to: "webshop#index", as: :webshop
  post "webshop/add_to_cart", to: "webshop#add_to_cart", as: :add_to_cart

  # Kosár és fizetés oldal (Kosár képernyőterv)
  get "cart", to: "cart#index", as: :cart
  post "cart/checkout", to: "cart#checkout", as: :checkout_cart
  post "cart/remove", to: "cart#remove_item", as: :remove_cart_item
  post "cart/abort", to: "cart#abort_order", as: :abort_cart

  # Megrendelés és Korábbi megrendeléseim oldalak
  get "orders", to: "orders#index", as: :orders
  get "orders/new", to: "orders#new", as: :new_order
  post "orders", to: "orders#create"
  get "orders/:id", to: "orders#show", as: :order
end
