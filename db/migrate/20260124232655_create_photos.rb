class CreatePhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :photos do |t|
      t.bigint :item_id, null: false
      t.string :status_key, null: true

      t.timestamps
    end

    add_index :photos, :item_id
    add_index :photos, :status_key
    add_foreign_key :photos, :items
    add_foreign_key :items, :photos, column: :cover_photo_id, on_delete: :nullify
  end
end
