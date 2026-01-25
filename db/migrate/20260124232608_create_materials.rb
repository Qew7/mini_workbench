class CreateMaterials < ActiveRecord::Migration[8.1]
  def change
    create_table :materials do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :materials, :name, unique: true
    add_check_constraint :materials, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_materials_name_not_empty"
  end
end
