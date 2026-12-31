# frozen_string_literal: true

class Collection < ApplicationRecord
  extend FriendlyId
  include CatalogVisibility
  include NameSearch

  has_many :comics, dependent: :nullify

  validates :name, presence: true, uniqueness: { case_sensitive: false }

  friendly_id :name, use: :slugged

  def should_generate_new_friendly_id?
    name_changed?
  end

  def export_attributes
    {
      name:,
      link_guia_dos_quadrinhos:,
    }
  end
end
