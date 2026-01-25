class Item < ApplicationRecord
  include Discard::Model

  belongs_to :user
  belongs_to :parent, class_name: "Item", optional: true
  has_many :children, class_name: "Item", foreign_key: :parent_id
  belongs_to :cover_photo, class_name: "Photo", optional: true
  has_many :photos, dependent: :destroy
  has_many :item_kits, dependent: :destroy
  has_many :kits, through: :item_kits
  has_many :item_materials, dependent: :destroy
  has_many :materials, through: :item_materials
  has_many :item_paints, dependent: :destroy
  has_many :paints, through: :item_paints
  has_many :item_tags, dependent: :destroy
  has_many :tags, through: :item_tags
  has_many :item_status_histories, dependent: :destroy

  enum :item_type, {
    model: 0,
    unit: 1,
    diorama: 2,
    army: 3
  }, prefix: :item_type

  enum :status, {
    dropped: -200,
    on_hold: -100,
    not_started: 0,
    planned: 25,
    scheduled: 50,
    assembled: 100,
    primed: 200,
    base_coated: 300,
    shaded: 350,
    highlighted: 400,
    detailing: 450,
    weathering: 470,
    finishing: 480,
    completed: 500
  }

  STATUS_KEYS = statuses.keys.map(&:to_s).freeze

  validates :name, presence: true
  validates :item_type, presence: true
  validates :status, presence: true
  validate :valid_parent_type
  validate :no_circular_reference
  validate :max_hierarchy_depth
  validate :cover_photo_belongs_to_item

  before_save :set_default_started_at
  after_save :update_parent_cached_status, if: :should_update_parent?
  after_destroy :update_parent_cached_status
  after_create :record_initial_status
  after_update :record_status_change, if: :saved_change_to_status?

  scope :with_children, -> { includes(:children) }
  scope :with_parent, -> { includes(:parent) }
  scope :root_items, -> { where(parent_id: nil) }
  scope :by_type, ->(type) { where(item_type: type) }
  scope :by_status, ->(status) { where(status: status) }
  scope :ordered_by_status, -> { order(:status) }

  def status_position
    status_before_type_cast
  end

  def set_default_started_at
    self.started_at ||= Time.current
  end

  def should_update_parent?
    saved_change_to_status? || saved_change_to_cached_status?
  end

  def update_parent_cached_status
    return unless parent

    3.times do |attempt|
      parent.with_lock do
        parent.reload if parent.persisted?
        parent.update_cached_status
        parent.update!(cached_status: parent.cached_status) if parent.changed?
        return
      end
    rescue ActiveRecord::StaleObjectError
      raise if attempt == 2
      parent.reload
    end
  end

  def update_cached_status
    self.cached_status = children.kept.any? ? calculate_children_status : status_before_type_cast
  end

  def calculate_children_status
    children.kept.minimum(Arel.sql("COALESCE(NULLIF(cached_status, 0), status)"))
  end

  def destroy_with_children!
    transaction do
      children.find_each(&:destroy_with_children!)
      destroy!
    end
  end

  def record_status_change(old_status: status_was, new_status: status)
    item_status_histories.create!(old_status: old_status, new_status: new_status)
  end

  def record_initial_status
    record_status_change(old_status: nil)
  end

  def self.max_hierarchy_depth_config
    Rails.application.config.max_item_hierarchy_depth
  end

  def self.has_circular_reference?(parent_id, check_id)
    return false if parent_id == check_id

    sql = build_ancestors_cte_sql
    result = connection.select_one(sanitize_sql([sql, parent_id, max_hierarchy_depth_config, check_id]))
    result["has_cycle"]
  end

  def self.hierarchy_depth_for(parent_id, target_id)
    sql = build_depth_calc_cte_sql(select_clause: "COALESCE(MAX(depth), 0) as current_depth", where_clause: "WHERE id = ?")
    result = connection.select_one(sanitize_sql([sql, parent_id, max_hierarchy_depth_config, target_id]))
    result["current_depth"].to_i
  end

  def self.parent_chain_depth(parent_id)
    sql = build_depth_calc_cte_sql(select_clause: "COALESCE(MAX(depth), 0) as chain_depth")
    result = connection.select_one(sanitize_sql([sql, parent_id, max_hierarchy_depth_config]))
    result["chain_depth"].to_i
  end

  def self.build_ancestors_cte_sql
    <<-SQL.squish
      WITH RECURSIVE ancestors AS (
        SELECT id, parent_id, 0 as level FROM items WHERE id = ? AND discarded_at IS NULL
        UNION ALL
        SELECT i.id, i.parent_id, a.level + 1
        FROM items i
        INNER JOIN ancestors a ON i.id = a.parent_id
        WHERE a.level < ? AND i.discarded_at IS NULL
      )
      SELECT EXISTS(SELECT 1 FROM ancestors WHERE id = ?) as has_cycle
    SQL
  end

  def self.build_depth_calc_cte_sql(select_clause:, where_clause: "")
    <<-SQL.squish
      WITH RECURSIVE depth_calc AS (
        SELECT id, parent_id, 0 as depth 
        FROM items 
        WHERE id = ? AND discarded_at IS NULL
        UNION ALL
        SELECT i.id, i.parent_id, d.depth + 1
        FROM items i
        INNER JOIN depth_calc d ON i.id = d.parent_id
        WHERE d.depth < ? AND i.discarded_at IS NULL
      )
      SELECT #{select_clause} 
      FROM depth_calc #{where_clause}
    SQL
  end

  private

  def valid_parent_type
    return unless parent

    allowed_children = {
      "army" => ["unit", "diorama", "model"],
      "unit" => ["model"],
      "diorama" => ["model", "unit", "army"],
      "model" => []
    }

    parent_type = parent.item_type.to_s
    child_type = item_type.to_s

    unless allowed_children[parent_type]&.include?(child_type)
      errors.add(:parent_id, "#{child_type} cannot have #{parent_type} as parent")
    end
  end

  def no_circular_reference
    return unless parent_id
    return if parent_id == id

    if Item.has_circular_reference?(parent_id, id)
      errors.add(:parent_id, "cannot create circular reference")
    end
  end

  def max_hierarchy_depth
    return unless parent_id
    max_depth = Item.max_hierarchy_depth_config

    parent_depth = Item.parent_chain_depth(parent_id)
    new_depth = parent_depth + 1

    if new_depth >= max_depth
      errors.add(:parent_id, "maximum depth of #{max_depth} exceeded")
    end
  end

  def cover_photo_belongs_to_item
    return unless cover_photo_id
    return unless cover_photo
    return if cover_photo.item_id == id || (!persisted? && cover_photo.item_id.blank?)

    error_message = persisted? ? "must belong to the same item" : "cannot use photo that belongs to another item"
    errors.add(:cover_photo_id, error_message)
  end
end
