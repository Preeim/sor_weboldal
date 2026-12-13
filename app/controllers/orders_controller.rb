class OrdersController < ApplicationController
  before_action :require_login, only: [ :new, :create, :show ]
  before_action :require_admin, only: [ :update_status ]
  before_action :set_order, only: [ :show, :update_status ]

  # Korábbi megrendeléseim oldal
  def index
    base_orders =
      if @session_user&.admin?
        Order.includes(:user, order_items: :product).order(created_at: :desc)
      elsif @session_user
        @session_user.orders.includes(order_items: :product).order(created_at: :desc)
      else
        Order.none
      end

    @statuses = base_orders.reorder(nil).distinct.pluck(:status)
    @orders = params[:status].present? ? base_orders.where(status: params[:status]) : base_orders
  end

  # Megrendelés leadása oldal
  def new
    @cart_items = @session_user.cart_items.includes(:product).order(:id)
    @total_price = @cart_items.sum(&:subtotal)
    @payment_methods = Order.payment_methods
    @order = Order.new(
      customer_name: @session_user.username,
      email: @session_user.email,
      shipping_address: @session_user.shipping_address,
      billing_address: @session_user.shipping_address,
      payment_method: @payment_methods.first
    )
  end

  
  def create
    @order = Order.create_from_cart!(user: @session_user, attributes: order_params)
    if @order.persisted?
      redirect_to order_path(@order), status: :see_other,
        notice: "Megrendelés sikeresen leadva! Rendelésszám: #{@order.order_number}."
    else
      @cart_items = @session_user.cart_items.includes(:product).order(:id)
      @total_price = @cart_items.sum(&:subtotal)
      @payment_methods = Order.payment_methods
      flash.now[:alert] = @order.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  end

  
  def show
    return if @order.nil?

    unless @order.user_id == @session_user.id || @session_user.admin?
      flash[:alert] = "Nincs jogosultságod ennek a megrendelésnek a megtekintéséhez."
      redirect_to orders_path
    end
  end

  # státusz frissítés
  def update_status
    return if @order.nil?

    if Order.statuses.include?(params[:status]) && @order.update(status: params[:status])
      redirect_to order_path(@order), status: :see_other, notice: "Megrendelés státusza frissítve: #{@order.status}."
    else
      redirect_to order_path(@order), status: :see_other, alert: "Érvénytelen státusz."
    end
  end

  private

  def set_order
    @order = Order.includes(:user, order_items: :product).find_by(id: params[:id])
    if @order.nil?
      flash[:alert] = "A keresett megrendelés nem található."
      redirect_to orders_path
    end
  end

  def order_params
    params.require(:order).permit(
      :customer_name, :email, :shipping_address, :billing_address, :payment_method, :note
    )
  end
end
