class CreateTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :tags, :name, unique: true
    add_check_constraint :tags, "name IS NOT NULL AND length(trim(name)) > 0", name: "check_tags_name_not_empty"
  end
end
