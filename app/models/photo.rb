class Photo < ApplicationRecord
  belongs_to :item
  has_one :cover_item, class_name: "Item", foreign_key: :cover_photo_id

  has_one_attached :image

  validates :item_id, presence: true
  validates :status_key, inclusion: {
    in: Item::STATUS_KEYS,
    allow_nil: true
  }
  validate :image_attached
  validate :image_content_type

  def image_attached
    errors.add(:image, "must be attached") unless image.attached?
  end

  def image_content_type
    return unless image.attached?

    unless image.content_type.in?(["image/png", "image/jpeg", "image/jpg", "image/gif"])
      errors.add(:image, "must be a PNG, JPEG, JPG, or GIF image")
    end
  end

  scope :by_status, ->(status_key) { where(status_key: status_key) }
  scope :without_status, -> { where(status_key: nil) }
  scope :ordered_by_created, -> { order(:created_at) }
  scope :recent, -> { order(created_at: :desc) }
end
