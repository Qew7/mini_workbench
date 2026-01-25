class CreateItemStatusHistory < ActiveRecord::Migration[8.1]
  def change
    create_table :item_status_histories do |t|
      t.bigint :item_id, null: false
      t.integer :old_status, null: true
      t.integer :new_status, null: false
      t.datetime :changed_at, null: false, default: -> { "CURRENT_TIMESTAMP" }
      t.bigint :changed_by_id, null: true

      t.timestamps
    end

    add_index :item_status_histories, :item_id
    add_index :item_status_histories, :changed_at
    add_index :item_status_histories, [:item_id, :changed_at]
    add_foreign_key :item_status_histories, :items
    add_foreign_key :item_status_histories, :users, column: :changed_by_id, on_delete: :nullify
  end
end
