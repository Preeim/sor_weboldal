class ProductsController < ApplicationController
  before_action :require_admin
  before_action :set_product, only: [ :edit, :update, :destroy ]

  # Adminisztrátori terméklista kezelése
  def index
    @products = Product.order(:id)
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to products_path, status: :see_other, notice: "A(z) '#{@product.name}' termék sikeresen hozzáadva!"
    else
      flash.now[:alert] = @product.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
      redirect_to products_path, status: :see_other, notice: "A(z) '#{@product.name}' termék adatai frissítve!"
    else
      flash.now[:alert] = @product.errors.full_messages.to_sentence
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    name = @product.name
    @product.destroy!
    redirect_to products_path, status: :see_other, notice: "A(z) '#{name}' termék törölve lett."
  end

  private

  def set_product
    @product = Product.find_by(id: params[:id])
    if @product.nil?
      flash[:alert] = "A keresett termék nem található."
      redirect_to products_path
    end
  end

  def product_params
    params.require(:product).permit(:name, :style, :abv, :ibu, :price)
  end
end
