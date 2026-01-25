class CreateItemPaints < ActiveRecord::Migration[8.1]
  def change
    create_table :item_paints do |t|
      t.bigint :item_id, null: false
      t.bigint :paint_id, null: false
      t.string :usage_note, null: true

      t.timestamps
    end

    add_index :item_paints, :item_id
    add_index :item_paints, :paint_id
    add_index :item_paints, [:item_id, :paint_id], unique: true
    add_foreign_key :item_paints, :items
    add_foreign_key :item_paints, :paints
  end
end
