class Kit < ApplicationRecord
  has_many :item_kits, dependent: :destroy
  has_many :items, through: :item_kits
  has_many :kit_models, dependent: :destroy
  belongs_to :user, optional: true

  before_validation :normalize_name

  validates :name, presence: true, length: { minimum: 1 }
  validates :name, uniqueness: { scope: :user_id }

  def self.find_or_create_by_name(name, user_id: nil)
    normalized = name.to_s.downcase.strip
    find_or_create_by!(name: normalized, user_id: user_id) do |kit|
      kit.display_name = name
    end
  end

  scope :global, -> { where(user_id: nil) }
  scope :custom, -> { where.not(user_id: nil) }
  scope :by_user, ->(user_id) { where(user_id: user_id) }
  scope :search_by_name, ->(query) {
    where("name ILIKE ? OR display_name ILIKE ?", "%#{query}%", "%#{query}%")
  }

  private

  def normalize_name
    self.name = name.to_s.downcase.strip if name.present?
  end
end
