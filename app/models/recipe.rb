class Recipe < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy

  validates :name, presence: true
  validates :style, presence: true
  validates :batch_size, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
end
