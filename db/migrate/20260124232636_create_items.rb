class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.bigint :parent_id, null: true
      t.integer :item_type, null: false
      t.string :name, null: false
      t.string :kit_name, null: true
      t.integer :status, null: false, default: 0
      t.integer :cached_status, null: false, default: 0
      t.datetime :started_at, null: true
      t.bigint :cover_photo_id, null: true
      t.text :notes, null: true
      t.integer :lock_version, null: false, default: 0
      t.datetime :discarded_at, null: true

      t.timestamps
    end

    add_index :items, :parent_id
    add_index :items, :item_type
    add_index :items, :status
    add_index :items, :cached_status
    add_index :items, :cover_photo_id
    add_index :items, :discarded_at
    add_foreign_key :items, :items, column: :parent_id, on_delete: :nullify

    add_check_constraint :items, "status IN (-200, -100, 0, 25, 50, 100, 200, 300, 350, 400, 450, 470, 480, 500)", name: "check_items_status"
    add_check_constraint :items, "item_type IN (0, 1, 2, 3)", name: "check_items_item_type"
    add_check_constraint :items, "cached_status IN (-200, -100, 0, 25, 50, 100, 200, 300, 350, 400, 450, 470, 480, 500)", name: "check_items_cached_status"
    add_check_constraint :items, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_items_name_not_empty"
  end
end
