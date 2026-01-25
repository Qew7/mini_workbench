class Paint < ApplicationRecord
  belongs_to :brand, class_name: "PaintBrand", foreign_key: "brand_id"
  has_many :item_paints, dependent: :destroy
  has_many :items, through: :item_paints

  enum :paint_type, {
    base: 0,
    layer: 1,
    wash: 2,
    contrast: 3,
    ink: 4
  }

  validates :brand_id, presence: true
  validates :name, presence: true, uniqueness: { scope: :brand_id }
  validates :hex_color, format: {
    with: /\A#?[0-9A-Fa-f]{6}\z/i,
    message: "must be a valid hex color (e.g., #RRGGBB or RRGGBB)"
  }, allow_nil: true

  scope :by_brand, ->(brand_id) { where(brand_id: brand_id) }
  scope :by_type, ->(type) { where(paint_type: type) }
  scope :search_by_name, ->(query) { where("name ILIKE ?", "%#{query}%") }
end
