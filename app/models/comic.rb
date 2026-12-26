# frozen_string_literal: true

class Comic < ApplicationRecord
  extend FriendlyId

  belongs_to :publisher
  belongs_to :publication_type
  belongs_to :book_binding
  belongs_to :paper_type
  belongs_to :collection, optional: true

  has_many :comic_authors, dependent: :destroy
  has_many :authors, -> { order(:name) }, through: :comic_authors

  has_many :comic_characters, dependent: :destroy
  has_many :characters, -> { order(:name) }, through: :comic_characters

  has_many :readings, dependent: :destroy
  accepts_nested_attributes_for :readings,
    allow_destroy: true,
    reject_if: :reading_blank?

  has_many :user_comics, dependent: :destroy
  has_many :owners, through: :user_comics, source: :user

  has_one_attached :cover_image

  validates :title, presence: true, uniqueness: { scope: [:issue_number, :published_year], case_sensitive: false }
  validates :page_count, numericality: { greater_than: 0 }, presence: true
  validates :published_year, numericality: { only_integer: true }, presence: true
  validates :story_count, numericality: { only_integer: true, greater_than: 0 }, presence: true
  validates :authors, presence: true
  validates :characters, presence: true
  validates :issue_number, numericality: { only_integer: true }, presence: true

  before_validation :remove_blank_author_ids

  friendly_id :slug_candidates, use: :slugged

  scope :matching_query, lambda { |query|
    table = arel_table
    expression = Arel::Nodes::NamedFunction.new(
      "concat_ws",
      [
        Arel::Nodes.build_quoted(" "),
        ::CatalogSearch.coalesce(table[:title]),
        ::CatalogSearch.coalesce(::CatalogSearch.cast_text(table[:issue_number])),
        ::CatalogSearch.coalesce(table[:issue_title]),
      ],
    )

    ::CatalogSearch.filter(all, query, expression)
  }

  scope :ordered_by_last_reading_for, lambda { |user|
    last_reads = Reading
      .where(user_id: user.id)
      .where.not(read_at: nil)
      .group(:comic_id)
      .select(:comic_id, Reading.arel_table[:read_at].maximum.as("last_read_at"))

    joins(<<~SQL.squish)
      LEFT OUTER JOIN (#{last_reads.to_sql}) AS last_reads
        ON last_reads.comic_id = #{table_name}.id
    SQL
      .order(
        Arel::Table.new(:last_reads)[:last_read_at].desc.nulls_last,
        arel_table[:created_at].desc,
      )
  }

  scope :visible_to, lambda { |user|
    return none if user.blank?
    return all if user.admin?

    owned_ids = UserComic.where(user_id: user.id).select(:comic_id)
    read_ids = Reading.where(user_id: user.id).where.not(read_at: nil).select(:comic_id)

    where(id: owned_ids).or(where(id: read_ids))
  }

  def slug_candidates
    if collection.present?
      [
        [:title, :issue_number, :published_year],
      ]
    else
      [
        [:title, :published_year],
      ]
    end
  end

  def should_generate_new_friendly_id?
    title_changed? || issue_number_changed? || published_year_changed? || collection_id_changed?
  end

  def owned_by?(user)
    return false if user.blank?

    if user_comics.loaded?
      user_comics.any? { |uc| uc.user_id == user.id }
    else
      user_comics.exists?(user_id: user.id)
    end
  end

  def read_by?(user)
    return false if user.blank?

    if readings.loaded?
      readings.any? { |r| r.user_id == user.id && r.read_at.present? }
    else
      readings.where(user_id: user.id).where.not(read_at: nil).exists?
    end
  end

  def readings_for(user)
    readings.where(user_id: user.id)
  end

  def dated_readings_for(user)
    return [] if user.blank?

    selected = if readings.loaded?
      readings.select { |reading| reading.user_id == user.id && reading.read_at.present? }
    else
      readings.where(user_id: user.id).where.not(read_at: nil)
    end

    selected.sort_by(&:read_at)
  end

  def export_attributes(user)
    {
      title:,
      page_count:,
      collection_name: collection&.name,
      published_year:,
      author_names: authors.map(&:name),
      character_names: characters.map(&:name),
      publisher_name: publisher.name,
      publication_type_name: publication_type.name,
      book_binding_name: book_binding.name,
      paper_type_name: paper_type.name,
      link_guia_dos_quadrinhos:,
      story_count:,
      owned: owned_by?(user),
      read_dates: export_read_dates(user),
      issue_number:,
      issue_title:,
    }
  end

  private

  def remove_blank_author_ids
    self.author_ids = author_ids.reject(&:blank?) if author_ids
  end

  def reading_blank?(attrs)
    attrs["read_at"].blank? && attrs["_destroy"] != "1"
  end

  def export_read_dates(user)
    dated_readings_for(user).map { |reading| reading.read_at.to_date.iso8601 }
  end
end
