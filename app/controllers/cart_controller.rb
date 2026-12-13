class CartController < ApplicationController
  # Kosár oldal - a bejelentkezett felhasználó kosár tételeinek megjelenítése adatbázisból
  def index
    @cart_items = @session_user ? @session_user.cart_items.includes(:product) : CartItem.none
    @total_price = @cart_items.sum(&:subtotal)
    @order = Order.new(
      email: @session_user&.email,
      shipping_address: @session_user&.shipping_address
    )
  end

  def remove_item
    redirect_to cart_path, status: :see_other, notice: "Kosár elem törlése előkészítve (teljes megvalósítás az 5. háziban)."
  end

  def checkout
    email = params.dig(:order, :email).presence || @session_user&.email || "megrendelo@pelda.hu"
    first_order = (@session_user&.orders || Order).first
    target = first_order ? order_path(first_order) : orders_path
    redirect_to target, status: :see_other, notice: "Teszt fizetés űrlap beküldve (#{email} – teljes megvalósítás az 5. háziban)."
  end

  def abort_order
    redirect_to webshop_path, status: :see_other, notice: "A rendelési folyamat megszakítva."
  end
end
