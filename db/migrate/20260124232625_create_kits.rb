class CreateKits < ActiveRecord::Migration[8.1]
  def change
    create_table :kits do |t|
      t.string :name, null: false
      t.string :display_name, null: true
      t.bigint :user_id, null: true
      t.text :notes, null: true

      t.timestamps
    end

    add_index :kits, :name
    add_index :kits, :user_id
    add_index :kits, [:user_id, :name], unique: true
    add_foreign_key :kits, :users, column: :user_id, on_delete: :nullify

    add_check_constraint :kits, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_kits_name_not_empty"
  end
end
