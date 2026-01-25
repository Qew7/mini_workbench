class User < ApplicationRecord
  include Discard::Model

  has_many :items, dependent: :destroy
  has_many :kits, dependent: :destroy
  has_many :item_status_histories, foreign_key: :changed_by_id, dependent: :nullify

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :telegram_id, uniqueness: true, allow_nil: true
  validates :telegram_handle, format: {
    with: /\A@?[a-zA-Z0-9_]{5,32}\z/,
    message: "must be a valid Telegram username (5-32 characters, alphanumeric and underscore)"
  }, allow_nil: true
  validates :locale, inclusion: { in: %w[en ru] }, allow_nil: true

  def full_name
    [first_name, last_name].compact.join(" ").presence || email.split("@").first
  end

  def admin?
    admin
  end

  scope :admins, -> { where(admin: true) }
  scope :regular_users, -> { where(admin: false) }
  scope :by_email, ->(email) { where("LOWER(email) = ?", email.downcase) }
  scope :by_telegram_id, ->(telegram_id) { where(telegram_id: telegram_id) }
  scope :search_by_name, ->(query) {
    where("first_name ILIKE ? OR last_name ILIKE ? OR email ILIKE ?",
          "%#{query}%", "%#{query}%", "%#{query}%")
  }
end
