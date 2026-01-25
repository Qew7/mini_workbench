class ItemStatusHistory < ApplicationRecord
  belongs_to :item
  belongs_to :changed_by, class_name: "User", optional: true

  before_validation :set_changed_at, on: :create

  validates :item_id, presence: true
  validates :new_status, presence: true
  validates :changed_at, presence: true

  scope :for_item, ->(item_id) { where(item_id: item_id) }
  scope :by_status, ->(status) { where(new_status: status) }
  scope :ordered_by_changed, -> { order(:changed_at) }
  scope :recent, -> { order(changed_at: :desc) }

  private

  def set_changed_at
    self.changed_at ||= Time.current
  end
end
