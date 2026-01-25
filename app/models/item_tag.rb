class ItemTag < ApplicationRecord
  belongs_to :item
  belongs_to :tag

  validates :item_id, presence: true
  validates :tag_id, presence: true
  validates :tag_id, uniqueness: { scope: :item_id }
end
