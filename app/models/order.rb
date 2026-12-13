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
end
