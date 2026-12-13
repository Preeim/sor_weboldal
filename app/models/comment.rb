class Comment < ApplicationRecord
  belongs_to :user
  belongs_to :recipe

  validates :text, presence: true
  validates :rating, inclusion: { in: 1..5 }
end
