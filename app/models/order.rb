class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :order_number, presence: true, uniqueness: true
  validates :customer_name, :email, :shipping_address, :payment_method, :status, presence: true

  def total_count
    order_items.sum(&:quantity)
  end

  def total_price
    order_items.sum(&:subtotal)
  end

  def self.payment_methods
    [
      "Bankkártyás teszt fizetés",
      "Utánvét (+490 Ft)",
      "Banki átutalás"
    ]
  end

  def self.statuses
    [
      "Feldolgozás alatt",
      "Szállítás alatt",
      "Kiszállítva",
      "Törölve"
    ]
  end

  def self.generate_order_number
    seq = (maximum(:id) || 0) + 1
    loop do
      candidate = format("SOR-%d-%04d", Time.current.year, seq)
      return candidate unless exists?(order_number: candidate)
      seq += 1
    end
  end

  def self.create_from_cart!(user:, attributes:)
    cart_items = user.cart_items.includes(:product).to_a
    order = user.orders.new(attributes)
    order.order_number = generate_order_number
    order.status = "Feldolgozás alatt"
    order.customer_name = user.username if order.customer_name.blank?
    order.email = user.email if order.email.blank?
    order.billing_address = order.shipping_address if order.billing_address.blank?
    order.payment_method = payment_methods.first if order.payment_method.blank?

    if cart_items.empty?
      order.errors.add(:base, "A kosár üres, nem adható le megrendelés.")
      return order
    end

    transaction do
      order.save!
      cart_items.each do |ci|
        order.order_items.create!(
          product: ci.product,
          quantity: ci.quantity,
          unit_price: ci.product.price
        )
      end
      user.cart_items.destroy_all
    end

    order
  rescue ActiveRecord::RecordInvalid
    order
  end
end
