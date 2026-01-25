class CreateItemMaterials < ActiveRecord::Migration[8.1]
  def change
    create_table :item_materials do |t|
      t.bigint :item_id, null: false
      t.bigint :material_id, null: false

      t.timestamps
    end

    add_index :item_materials, :item_id
    add_index :item_materials, :material_id
    add_index :item_materials, [:item_id, :material_id], unique: true
    add_foreign_key :item_materials, :items
    add_foreign_key :item_materials, :materials
  end
end
