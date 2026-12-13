class WebshopController < ApplicationController
  before_action :require_login, only: [ :add_to_cart ]

  # Webshop oldal - termékek listázása és szűrése típus, ABV, IBU és ár szerint
  def index
    @styles = Product.styles
    @products = Product.order(:id)

    @products = @products.where(style: params[:style]) if params[:style].present?
    @products = @products.where("abv <= ?", params[:max_abv].to_f) if params[:max_abv].present?
    @products = @products.where("ibu <= ?", params[:max_ibu].to_i) if params[:max_ibu].present?
    @products = @products.where("price <= ?", params[:max_price].to_i) if params[:max_price].present?
  end

  # Termék kosárba helyezése (CartItem létrehozása vagy darabszám növelése)
  def add_to_cart
    product = Product.find_by(id: params[:product_id])
    if product.nil?
      redirect_to webshop_path, status: :see_other, alert: "A kiválasztott termék nem található."
      return
    end

    cart_item = @session_user.cart_items.find_or_initialize_by(product: product)
    cart_item.quantity = cart_item.persisted? ? cart_item.quantity + 1 : 1
    cart_item.save!

    redirect_to webshop_path, status: :see_other, notice: "#{product.name} a kosárba került (jelenleg #{cart_item.quantity} db)."
  end
end
