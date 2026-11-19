class Review < ApplicationRecord
  belongs_to :customer
  belongs_to :reviewable, polymorphic: true, counter_cache: true
  validates :rating, :body, presence: true
  validates :customer_id, uniqueness: {
    scope: [ :reviewable_id, :reviewable_type ],
    message: "has already reviewd this item"
  }
  validates :rating, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 10 }
end
