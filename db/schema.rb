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

ActiveRecord::Schema[8.1].define(version: 2025_10_26_155246) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "cart_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_id", null: false
    t.integer "quantity"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["product_id"], name: "index_cart_items_on_product_id"
    t.index ["user_id"], name: "index_cart_items_on_user_id"
  end

  create_table "mfa_tokens", force: :cascade do |t|
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.datetime "updated_at", null: false
    t.boolean "used"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_mfa_tokens_on_user_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "order_id", null: false
    t.bigint "product_id", null: false
    t.integer "quantity"
    t.decimal "unit_price"
    t.datetime "updated_at", null: false
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
  end

  create_table "orders", force: :cascade do |t|
    t.string "billing_address"
    t.datetime "created_at", null: false
    t.boolean "mfa_verified"
    t.json "risk_data"
    t.string "shipping_address"
    t.string "status"
    t.decimal "total_amount"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "products", force: :cascade do |t|
    t.boolean "active"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "image_url"
    t.json "metadata"
    t.string "name"
    t.decimal "price"
    t.integer "stock_quantity"
    t.datetime "updated_at", null: false
  end

  create_table "risk_predictions", force: :cascade do |t|
    t.string "actual_outcome"
    t.datetime "created_at", null: false
    t.json "features"
    t.string "model_version"
    t.float "risk_score"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_risk_predictions_on_user_id"
  end

  create_table "user_behavior_patterns", force: :cascade do |t|
    t.float "avg_browsing_speed"
    t.float "avg_cart_value"
    t.integer "common_login_hour"
    t.datetime "created_at", null: false
    t.datetime "last_updated"
    t.json "typical_behavior"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_behavior_patterns_on_user_id"
  end

  create_table "user_sessions", force: :cascade do |t|
    t.json "behavioral_metrics"
    t.datetime "created_at", null: false
    t.string "device_fingerprint"
    t.string "ip_address"
    t.datetime "last_activity_at"
    t.string "location"
    t.datetime "login_at"
    t.string "session_token"
    t.boolean "suspicious"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_user_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.json "behavioral_data"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "phone"
    t.string "provider"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "uid"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "cart_items", "products"
  add_foreign_key "cart_items", "users"
  add_foreign_key "mfa_tokens", "users"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "users"
  add_foreign_key "risk_predictions", "users"
  add_foreign_key "user_behavior_patterns", "users"
  add_foreign_key "user_sessions", "users"
end
