class HomeController < ApplicationController
  # Main oldal (Üdvözlő képernyő)
  def index
    @featured_products = Product.order(:id).limit(3)
    @latest_recipes = Recipe.includes(:user).order(created_at: :desc)
  end
end
