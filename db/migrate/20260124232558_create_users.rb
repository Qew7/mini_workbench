class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: true
      t.string :first_name, null: true
      t.string :last_name, null: true
      t.string :telegram_handle, null: true
      t.bigint :telegram_id, null: true
      t.string :timezone, null: true, default: "UTC"
      t.string :locale, null: true, default: "en"
      t.boolean :admin, null: false, default: false
      t.datetime :discarded_at, null: true

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, :telegram_id, unique: true
    add_index :users, :telegram_handle
    add_index :users, :discarded_at
    add_index :users, :admin
  end
end
