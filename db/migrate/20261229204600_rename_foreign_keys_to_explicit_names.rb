# frozen_string_literal: true

class RenameForeignKeysToExplicitNames < ActiveRecord::Migration[7.1]
  FOREIGN_KEYS = [
    { from: :active_storage_attachments, to: :active_storage_blobs, column: :blob_id },
    { from: :active_storage_variant_records, to: :active_storage_blobs, column: :blob_id },
    { from: :comic_authors, to: :authors },
    { from: :comic_authors, to: :comics },
    { from: :comic_characters, to: :characters },
    { from: :comic_characters, to: :comics },
    { from: :comics, to: :book_bindings },
    { from: :comics, to: :collections },
    { from: :comics, to: :paper_types },
    { from: :comics, to: :publication_types },
    { from: :comics, to: :publishers },
    { from: :readings, to: :comics },
    { from: :readings, to: :users },
    { from: :user_comics, to: :comics },
    { from: :user_comics, to: :users },
  ].freeze

  def up
    FOREIGN_KEYS.each { |foreign_key| rename_foreign_key(foreign_key, explicit_name(foreign_key)) }
  end

  def down
    FOREIGN_KEYS.each { |foreign_key| rename_foreign_key(foreign_key, nil) }
  end

  private

  def rename_foreign_key(foreign_key, name)
    options = foreign_key.slice(:column)
    remove_foreign_key(foreign_key[:from], foreign_key[:to], **options)
    options[:name] = name if name
    add_foreign_key(foreign_key[:from], foreign_key[:to], **options)
  end

  def explicit_name(foreign_key)
    column = foreign_key[:column] || "#{foreign_key[:to].to_s.singularize}_id"
    "#{foreign_key[:from]}_#{column}_fk"
  end
end
