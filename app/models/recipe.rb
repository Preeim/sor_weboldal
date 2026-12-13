class Recipe < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy

  validates :name, presence: true
  validates :style, presence: true
  validates :batch_size, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  def average_rating
    return nil if comments.empty?

    (comments.sum(&:rating).to_f / comments.size).round(1)
  end
end
