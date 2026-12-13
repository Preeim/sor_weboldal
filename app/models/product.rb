class Product < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :destroy

  validates :name, presence: true
  validates :style, presence: true
  validates :abv, numericality: { greater_than_or_equal_to: 0 }
  validates :ibu, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :price, numericality: { only_integer: true, greater_than: 0 }

  def self.styles
    distinct.order(:style).pluck(:style)
  end
end
