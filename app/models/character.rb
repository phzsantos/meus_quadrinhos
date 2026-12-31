# frozen_string_literal: true

class Character < ApplicationRecord
  extend FriendlyId
  include CatalogVisibility
  include NameSearch

  has_many :comic_characters, dependent: :restrict_with_error
  has_many :comics, through: :comic_characters

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  friendly_id :name, use: :slugged

  def should_generate_new_friendly_id?
    name_changed?
  end

  def export_attributes
    name
  end
end
