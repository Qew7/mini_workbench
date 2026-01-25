# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_25_012455) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "item_kits", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.bigint "kit_id", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id", "kit_id"], name: "index_item_kits_on_item_id_and_kit_id", unique: true
    t.index ["item_id"], name: "index_item_kits_on_item_id"
    t.index ["kit_id"], name: "index_item_kits_on_kit_id"
  end

  create_table "item_materials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.bigint "material_id", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id", "material_id"], name: "index_item_materials_on_item_id_and_material_id", unique: true
    t.index ["item_id"], name: "index_item_materials_on_item_id"
    t.index ["material_id"], name: "index_item_materials_on_material_id"
  end

  create_table "item_paints", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.bigint "paint_id", null: false
    t.datetime "updated_at", null: false
    t.string "usage_note"
    t.index ["item_id", "paint_id"], name: "index_item_paints_on_item_id_and_paint_id", unique: true
    t.index ["item_id"], name: "index_item_paints_on_item_id"
    t.index ["paint_id"], name: "index_item_paints_on_paint_id"
  end

  create_table "item_status_histories", force: :cascade do |t|
    t.datetime "changed_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "changed_by_id"
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.integer "new_status", null: false
    t.integer "old_status"
    t.datetime "updated_at", null: false
    t.index ["changed_at"], name: "index_item_status_histories_on_changed_at"
    t.index ["item_id", "changed_at"], name: "index_item_status_histories_on_item_id_and_changed_at"
    t.index ["item_id"], name: "index_item_status_histories_on_item_id"
  end

  create_table "item_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["item_id", "tag_id"], name: "index_item_tags_on_item_id_and_tag_id", unique: true
    t.index ["item_id"], name: "index_item_tags_on_item_id"
    t.index ["tag_id"], name: "index_item_tags_on_tag_id"
  end

  create_table "items", force: :cascade do |t|
    t.integer "cached_status", default: 0, null: false
    t.bigint "cover_photo_id"
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.integer "item_type", null: false
    t.string "kit_name"
    t.integer "lock_version", default: 0, null: false
    t.string "name", null: false
    t.text "notes"
    t.bigint "parent_id"
    t.datetime "started_at"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["cached_status"], name: "index_items_on_cached_status"
    t.index ["cover_photo_id"], name: "index_items_on_cover_photo_id"
    t.index ["discarded_at"], name: "index_items_on_discarded_at"
    t.index ["item_type"], name: "index_items_on_item_type"
    t.index ["parent_id"], name: "index_items_on_parent_id"
    t.index ["status"], name: "index_items_on_status"
    t.index ["user_id"], name: "index_items_on_user_id"
    t.check_constraint "cached_status = ANY (ARRAY['-200'::integer, '-100'::integer, 0, 25, 50, 100, 200, 300, 350, 400, 450, 470, 480, 500])", name: "check_items_cached_status"
    t.check_constraint "item_type = ANY (ARRAY[0, 1, 2, 3])", name: "check_items_item_type"
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_items_name_not_empty"
    t.check_constraint "status = ANY (ARRAY['-200'::integer, '-100'::integer, 0, 25, 50, 100, 200, 300, 350, 400, 450, 470, 480, 500])", name: "check_items_status"
  end

  create_table "kit_models", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "kit_id", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["kit_id", "name"], name: "index_kit_models_on_kit_id_and_name", unique: true
    t.index ["kit_id"], name: "index_kit_models_on_kit_id"
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_kit_models_name_not_empty"
  end

  create_table "kits", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "display_name"
    t.string "name", null: false
    t.text "notes"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["name"], name: "index_kits_on_name"
    t.index ["user_id", "name"], name: "index_kits_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_kits_on_user_id"
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_kits_name_not_empty"
  end

  create_table "materials", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_materials_on_name", unique: true
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_materials_name_not_empty"
  end

  create_table "paint_brands", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_paint_brands_on_name", unique: true
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_paint_brands_name_not_empty"
  end

  create_table "paints", force: :cascade do |t|
    t.bigint "brand_id", null: false
    t.datetime "created_at", null: false
    t.string "hex_color"
    t.string "line"
    t.string "name", null: false
    t.integer "paint_type", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["brand_id", "name"], name: "index_paints_on_brand_id_and_name", unique: true
    t.index ["brand_id"], name: "index_paints_on_brand_id"
    t.check_constraint "hex_color IS NULL OR lower(hex_color::text) ~ '^#?[0-9a-f]{6}$'::text", name: "check_paints_hex_color_format"
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_paints_name_not_empty"
    t.check_constraint "paint_type = ANY (ARRAY[0, 1, 2, 3, 4])", name: "check_paints_paint_type"
  end

  create_table "photos", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "item_id", null: false
    t.string "status_key"
    t.datetime "updated_at", null: false
    t.index ["item_id"], name: "index_photos_on_item_id"
    t.index ["status_key"], name: "index_photos_on_status_key"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
    t.check_constraint "name IS NOT NULL AND length(TRIM(BOTH FROM name)) > 0", name: "check_tags_name_not_empty"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "discarded_at"
    t.string "email"
    t.string "first_name"
    t.string "last_name"
    t.string "locale", default: "en"
    t.string "telegram_handle"
    t.bigint "telegram_id"
    t.string "timezone", default: "UTC"
    t.datetime "updated_at", null: false
    t.index ["admin"], name: "index_users_on_admin"
    t.index ["discarded_at"], name: "index_users_on_discarded_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["telegram_handle"], name: "index_users_on_telegram_handle"
    t.index ["telegram_id"], name: "index_users_on_telegram_id", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "item_kits", "items"
  add_foreign_key "item_kits", "kits"
  add_foreign_key "item_materials", "items"
  add_foreign_key "item_materials", "materials"
  add_foreign_key "item_paints", "items"
  add_foreign_key "item_paints", "paints"
  add_foreign_key "item_status_histories", "items"
  add_foreign_key "item_status_histories", "users", column: "changed_by_id", on_delete: :nullify
  add_foreign_key "item_tags", "items"
  add_foreign_key "item_tags", "tags"
  add_foreign_key "items", "items", column: "parent_id", on_delete: :nullify
  add_foreign_key "items", "photos", column: "cover_photo_id", on_delete: :nullify
  add_foreign_key "items", "users"
  add_foreign_key "kit_models", "kits"
  add_foreign_key "kits", "users", on_delete: :nullify
  add_foreign_key "paints", "paint_brands", column: "brand_id"
  add_foreign_key "photos", "items"
end
