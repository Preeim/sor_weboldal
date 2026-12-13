class OrdersController < ApplicationController
  # Korábbi megrendeléseim oldal - bejelentkezett felhasználó rendelései adatbázisból
  def index
    base_orders =
      if @session_user&.admin?
        Order.includes(order_items: :product).order(created_at: :desc)
      elsif @session_user
        @session_user.orders.includes(order_items: :product).order(created_at: :desc)
      else
        Order.none
      end

    @statuses = base_orders.reorder(nil).distinct.pluck(:status)
    @orders = params[:status].present? ? base_orders.where(status: params[:status]) : base_orders
  end

  # Megrendelés oldal - modell példány inicializálása a rendelési formhoz
  def new
    @cart_items = @session_user ? @session_user.cart_items.includes(:product) : CartItem.none
    @total_price = @cart_items.sum(&:subtotal)
    @payment_methods = Order.payment_methods
    @order = Order.new(
      customer_name: @session_user&.username,
      email: @session_user&.email,
      shipping_address: @session_user&.shipping_address,
      billing_address: @session_user&.shipping_address,
      payment_method: @payment_methods.first
    )
  end

  # Egy konkrét megrendelés részletei
  def show
    @order = Order.includes(order_items: :product).find_by(id: params[:id])
    if @order.nil?
      flash[:alert] = "A keresett megrendelés nem található."
      redirect_to orders_path
    end
  end

  def create
    email = params.dig(:order, :email).presence || @session_user&.email || "megrendelo@pelda.hu"
    payment = params.dig(:order, :payment_method).presence || "Bankkártyás teszt fizetés"
    first_order = (@session_user&.orders || Order).first
    target = first_order ? order_path(first_order) : orders_path
    redirect_to target, status: :see_other,
      notice: "Megrendelés űrlap beküldve (#{payment}, #{email} – teljes mentés az 5. háziban)."
  end
end
