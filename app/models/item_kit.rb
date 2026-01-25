class ItemKit < ApplicationRecord
  belongs_to :item
  belongs_to :kit

  validates :item_id, presence: true
  validates :kit_id, presence: true
  validates :kit_id, uniqueness: { scope: :item_id }
end
