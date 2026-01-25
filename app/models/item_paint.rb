class ItemPaint < ApplicationRecord
  belongs_to :item
  belongs_to :paint

  validates :item_id, presence: true
  validates :paint_id, presence: true
  validates :paint_id, uniqueness: { scope: :item_id }
end
