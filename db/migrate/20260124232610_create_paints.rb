class CreatePaints < ActiveRecord::Migration[8.1]
  def change
    create_table :paints do |t|
      t.bigint :brand_id, null: false
      t.string :line, null: true
      t.string :name, null: false
      t.string :hex_color, null: true
      t.integer :paint_type, null: false, default: 0

      t.timestamps
    end

    add_index :paints, :brand_id
    add_index :paints, [:brand_id, :name], unique: true
    add_foreign_key :paints, :paint_brands, column: :brand_id

    add_check_constraint :paints, "paint_type IN (0, 1, 2, 3, 4)", name: "check_paints_paint_type"
    add_check_constraint :paints, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_paints_name_not_empty"
    add_check_constraint :paints, "hex_color IS NULL OR (LOWER(hex_color) ~ '^#?[0-9a-f]{6}$')", name: "check_paints_hex_color_format"
  end
end
