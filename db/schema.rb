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

ActiveRecord::Schema[7.1].define(version: 2026_12_29_204600) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "active_storage_attachments", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.uuid "record_id", null: false
    t.uuid "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "authors", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_authors_on_name", unique: true
    t.index ["slug"], name: "index_authors_on_slug", unique: true
  end

  create_table "book_bindings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_book_bindings_on_name", unique: true
    t.index ["slug"], name: "index_book_bindings_on_slug", unique: true
  end

  create_table "characters", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_characters_on_name", unique: true
    t.index ["slug"], name: "index_characters_on_slug", unique: true
  end

  create_table "collections", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.string "link_guia_dos_quadrinhos"
    t.index ["name"], name: "index_collections_on_name", unique: true
    t.index ["slug"], name: "index_collections_on_slug", unique: true
  end

  create_table "comic_authors", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "comic_id", null: false
    t.uuid "author_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_comic_authors_on_author_id"
    t.index ["comic_id"], name: "index_comic_authors_on_comic_id"
  end

  create_table "comic_characters", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "comic_id", null: false
    t.uuid "character_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["character_id"], name: "index_comic_characters_on_character_id"
    t.index ["comic_id"], name: "index_comic_characters_on_comic_id"
  end

  create_table "comics", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "title", null: false
    t.integer "page_count", null: false
    t.integer "published_year", null: false
    t.uuid "publisher_id", null: false
    t.uuid "publication_type_id", null: false
    t.uuid "book_binding_id", null: false
    t.uuid "paper_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.string "link_guia_dos_quadrinhos"
    t.integer "story_count", null: false
    t.uuid "collection_id"
    t.integer "issue_number", null: false
    t.string "issue_title"
    t.index ["book_binding_id"], name: "index_comics_on_book_binding_id"
    t.index ["collection_id"], name: "index_comics_on_collection_id"
    t.index ["issue_number"], name: "index_comics_on_issue_number"
    t.index ["paper_type_id"], name: "index_comics_on_paper_type_id"
    t.index ["publication_type_id"], name: "index_comics_on_publication_type_id"
    t.index ["publisher_id"], name: "index_comics_on_publisher_id"
    t.index ["slug"], name: "index_comics_on_slug", unique: true
    t.index ["title", "issue_number", "published_year"], name: "index_comics_on_title_and_issue_number_and_published_year", unique: true
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "paper_types", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_paper_types_on_name", unique: true
    t.index ["slug"], name: "index_paper_types_on_slug", unique: true
  end

  create_table "publication_types", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_publication_types_on_name", unique: true
    t.index ["slug"], name: "index_publication_types_on_slug", unique: true
  end

  create_table "publishers", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.index ["name"], name: "index_publishers_on_name", unique: true
    t.index ["slug"], name: "index_publishers_on_slug", unique: true
  end

  create_table "readings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "comic_id", null: false
    t.date "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["comic_id"], name: "index_readings_on_comic_id"
    t.index ["user_id", "read_at"], name: "index_readings_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_readings_on_user_id"
  end

  create_table "user_comics", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "user_id", null: false
    t.uuid "comic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["comic_id"], name: "index_user_comics_on_comic_id"
    t.index ["user_id", "comic_id"], name: "index_user_comics_on_user_id_and_comic_id", unique: true
    t.index ["user_id"], name: "index_user_comics_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "admin", default: false, null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id", name: "active_storage_attachments_blob_id_fk"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id", name: "active_storage_variant_records_blob_id_fk"
  add_foreign_key "comic_authors", "authors", name: "comic_authors_author_id_fk"
  add_foreign_key "comic_authors", "comics", name: "comic_authors_comic_id_fk"
  add_foreign_key "comic_characters", "characters", name: "comic_characters_character_id_fk"
  add_foreign_key "comic_characters", "comics", name: "comic_characters_comic_id_fk"
  add_foreign_key "comics", "book_bindings", name: "comics_book_binding_id_fk"
  add_foreign_key "comics", "collections", name: "comics_collection_id_fk"
  add_foreign_key "comics", "paper_types", name: "comics_paper_type_id_fk"
  add_foreign_key "comics", "publication_types", name: "comics_publication_type_id_fk"
  add_foreign_key "comics", "publishers", name: "comics_publisher_id_fk"
  add_foreign_key "readings", "comics", name: "readings_comic_id_fk"
  add_foreign_key "readings", "users", name: "readings_user_id_fk"
  add_foreign_key "user_comics", "comics", name: "user_comics_comic_id_fk"
  add_foreign_key "user_comics", "users", name: "user_comics_user_id_fk"
end
