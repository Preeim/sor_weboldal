class CartController < ApplicationController
  before_action :require_login, only: [ :update_quantity, :remove_item, :checkout, :abort_order ]

  # Kosár oldal - a bejelentkezett felhasználó kosár tételeinek megjelenítése
  def index
    @cart_items = @session_user ? @session_user.cart_items.includes(:product).order(:id) : CartItem.none
    @total_price = @cart_items.sum(&:subtotal)
    @order = Order.new(
      customer_name: @session_user&.username,
      email: @session_user&.email,
      shipping_address: @session_user&.shipping_address
    )
  end

  # Darabszám módosítása a kosárban
  def update_quantity
    cart_item = @session_user.cart_items.find_by(id: params[:id])
    if cart_item.nil?
      redirect_to cart_path, status: :see_other, alert: "A kosár elem nem található."
      return
    end

    new_qty = params[:quantity].to_i
    if new_qty <= 0
      cart_item.destroy!
      redirect_to cart_path, status: :see_other, notice: "#{cart_item.product.name} eltávolítva a kosárból."
    else
      cart_item.update!(quantity: new_qty)
      redirect_to cart_path, status: :see_other, notice: "#{cart_item.product.name} darabszáma frissítve (#{new_qty} db)."
    end
  end

  # Egy elem eltávolítása a kosárból
  def remove_item
    cart_item = @session_user.cart_items.find_by(id: params[:id])
    if cart_item
      name = cart_item.product.name
      cart_item.destroy!
      redirect_to cart_path, status: :see_other, notice: "#{name} eltávolítva a kosárból."
    else
      redirect_to cart_path, status: :see_other, alert: "A kosár elem nem található."
    end
  end

  # Gyors teszt fizetés a Kosár oldalról (Order + OrderItem mentése és kosár ürítése)
  def checkout
    order = Order.create_from_cart!(user: @session_user, attributes: checkout_params)
    if order.persisted?
      redirect_to order_path(order), status: :see_other,
        notice: "Sikeres teszt fizetés! Rendelésszám: #{order.order_number}. Visszaigazolás elküldve: #{order.email}."
    else
      redirect_to cart_path, status: :see_other, alert: order.errors.full_messages.to_sentence
    end
  end

  # Rendelési folyamat megszakítása (kosár kiürítése)
  def abort_order
    @session_user.cart_items.destroy_all
    redirect_to webshop_path, status: :see_other, notice: "A rendelési folyamat megszakítva, a kosár kiürítve."
  end

  private

  def checkout_params
    params.require(:order).permit(:shipping_address, :email)
  end
end
