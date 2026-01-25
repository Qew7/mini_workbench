class ItemMaterial < ApplicationRecord
  belongs_to :item
  belongs_to :material

  validates :item_id, presence: true
  validates :material_id, presence: true
  validates :material_id, uniqueness: { scope: :item_id }
end
