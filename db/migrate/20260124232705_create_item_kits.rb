class CreateItemKits < ActiveRecord::Migration[8.1]
  def change
    create_table :item_kits do |t|
      t.bigint :item_id, null: false
      t.bigint :kit_id, null: false

      t.timestamps
    end

    add_index :item_kits, :item_id
    add_index :item_kits, :kit_id
    add_index :item_kits, [:item_id, :kit_id], unique: true
    add_foreign_key :item_kits, :items
    add_foreign_key :item_kits, :kits
  end
end
