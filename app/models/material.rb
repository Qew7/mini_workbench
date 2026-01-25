class Material < ApplicationRecord
  has_many :item_materials, dependent: :destroy
  has_many :items, through: :item_materials

  validates :name, presence: true, uniqueness: true

  scope :ordered_by_name, -> { order(:name) }
end
