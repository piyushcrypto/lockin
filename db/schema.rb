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

ActiveRecord::Schema[8.1].define(version: 2026_01_13_001202) do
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

  create_table "chat_read_receipts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "last_read_at", default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.bigint "trip_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["trip_id"], name: "index_chat_read_receipts_on_trip_id"
    t.index ["user_id", "trip_id"], name: "index_chat_read_receipts_on_user_id_and_trip_id", unique: true
    t.index ["user_id"], name: "index_chat_read_receipts_on_user_id"
  end

  create_table "join_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "message"
    t.integer "status", default: 0, null: false
    t.bigint "trip_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["status"], name: "index_join_requests_on_status"
    t.index ["trip_id"], name: "index_join_requests_on_trip_id"
    t.index ["user_id", "trip_id"], name: "index_join_requests_on_user_id_and_trip_id", unique: true
    t.index ["user_id"], name: "index_join_requests_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.bigint "trip_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["trip_id"], name: "index_messages_on_trip_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "trips", force: :cascade do |t|
    t.integer "budget_per_person"
    t.integer "budget_tier", default: 0
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "image_source", default: 0
    t.string "image_url"
    t.string "location", null: false
    t.integer "max_people", default: 4
    t.string "mode_of_travel", default: "Any"
    t.integer "people_joined", default: 1
    t.integer "preferred_gender", default: 0
    t.boolean "private_car", default: false
    t.boolean "sponsoring", default: false
    t.date "start_date", null: false
    t.string "template_image"
    t.string "title", null: false
    t.integer "trip_duration", default: 1
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["budget_tier"], name: "index_trips_on_budget_tier"
    t.index ["location"], name: "index_trips_on_location"
    t.index ["start_date"], name: "index_trips_on_start_date"
    t.index ["user_id"], name: "index_trips_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.integer "age"
    t.string "avatar_url"
    t.string "based_in"
    t.text "bio"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.boolean "email_verified", default: false
    t.string "encrypted_password", default: "", null: false
    t.integer "gender", default: 0
    t.string "location"
    t.string "mobile_number"
    t.boolean "mobile_verified", default: false
    t.string "name"
    t.boolean "profile_completed", default: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.string "username"
    t.boolean "verified", default: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["mobile_number"], name: "index_users_on_mobile_number", unique: true, where: "(mobile_number IS NOT NULL)"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "chat_read_receipts", "trips"
  add_foreign_key "chat_read_receipts", "users"
  add_foreign_key "join_requests", "trips"
  add_foreign_key "join_requests", "users"
  add_foreign_key "messages", "trips"
  add_foreign_key "messages", "users"
  add_foreign_key "trips", "users"
end
