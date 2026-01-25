class KitModel < ApplicationRecord
  belongs_to :kit

  validates :kit_id, presence: true
  validates :name, presence: true
  validates :name, uniqueness: { scope: :kit_id }
end
