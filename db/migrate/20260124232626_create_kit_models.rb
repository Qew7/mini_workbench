class CreateKitModels < ActiveRecord::Migration[8.1]
  def change
    create_table :kit_models do |t|
      t.bigint :kit_id, null: false
      t.string :name, null: false

      t.timestamps
    end

    add_index :kit_models, :kit_id
    add_index :kit_models, [:kit_id, :name], unique: true
    add_foreign_key :kit_models, :kits

    add_check_constraint :kit_models, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_kit_models_name_not_empty"
  end
end
