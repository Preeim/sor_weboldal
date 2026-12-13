class WebshopController < ApplicationController
  # Webshop oldal - termékek listázása és szűrése típus, ABV, IBU és ár szerint (ActiveRecord)
  def index
    @styles = Product.styles
    @products = Product.order(:id)

    @products = @products.where(style: params[:style]) if params[:style].present?
    @products = @products.where("abv <= ?", params[:max_abv].to_f) if params[:max_abv].present?
    @products = @products.where("ibu <= ?", params[:max_ibu].to_i) if params[:max_ibu].present?
    @products = @products.where("price <= ?", params[:max_price].to_i) if params[:max_price].present?
  end

  def add_to_cart
    product = Product.find_by(id: params[:product_id])
    product_name = product ? product.name : "Termék"
    redirect_to webshop_path, status: :see_other, notice: "#{product_name} kosárba helyezése előkészítve."
  end
end
