class Tag < ApplicationRecord
  has_many :item_tags, dependent: :destroy
  has_many :items, through: :item_tags

  validates :name, presence: true, uniqueness: true

  scope :ordered_by_name, -> { order(:name) }
  scope :search_by_name, ->(query) { where("name ILIKE ?", "%#{query}%") }
end
