class PaintBrand < ApplicationRecord
  has_many :paints, dependent: :destroy, foreign_key: "brand_id"

  validates :name, presence: true, uniqueness: true

  scope :ordered_by_name, -> { order(:name) }
end
