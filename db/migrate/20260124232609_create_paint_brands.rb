class CreatePaintBrands < ActiveRecord::Migration[8.1]
  def change
    create_table :paint_brands do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :paint_brands, :name, unique: true
    add_check_constraint :paint_brands, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_paint_brands_name_not_empty"
  end
end
