# frozen_string_literal: true

class ComicsController < ApplicationController
  include UserScopedReadings

  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show, :browse, :export]
  before_action :set_comic, only: [:show, :edit, :update, :destroy]

  # GET /comics
  def index
    @comics = Comic.where(id: Comic.visible_to(current_user).select(:id))
      .matching_query(params[:q])
      .with_attached_cover_image
      .includes(:collection, :readings, :user_comics)
      .ordered_by_last_reading_for(current_user)
      .page(params[:page])
      .per(20)
  end

  # GET /comics/browse
  def browse
    @comics = Comic
      .with_attached_cover_image
      .includes(:collection)
      .where.not(id: current_user.owned_comics.select(:id))
      .order(:title, :issue_number)
  end

  # GET /comics/1
  def show
    @user_readings = @comic.readings_for(current_user).order(:read_at)
  end

  # GET /comics/new
  def new
    @comic = Comic.new
    load_comic_form
  end

  # GET /comics/1/edit
  def edit
    load_comic_form
  end

  def export
    comics = export_comics_scope
      .includes(
        :publisher,
        :publication_type,
        :book_binding,
        :paper_type,
        :collection,
        :authors,
        :characters,
        :readings,
        :user_comics,
      )
      .order(:created_at)

    render(json: comics.map { |comic| export_comic(comic) })
  end

  # POST /comics
  def create
    @comic = Comic.new(comic_params)
    assign_current_user_to_readings(@comic)

    if comic_params[:cover_image].blank?
      @comic.errors.add(:cover_image, :blank)

      return render_comic_form(:new)
    end

    if @comic.save
      current_user.user_comics.find_or_create_by!(comic: @comic)
      redirect_to(@comic, notice: "Quadrinho criado com sucesso.")
    else
      render_comic_form(:new)
    end
  end

  # PATCH/PUT /comics/1
  def update
    if comic_params[:cover_image].blank? && !@comic.cover_image.attached?
      @comic.errors.add(:cover_image, :blank)

      return render_comic_form(:edit)
    end

    saved = false
    ActiveRecord::Base.transaction do
      @comic.assign_attributes(comic_params)
      assign_current_user_to_readings(@comic)
      saved = @comic.save
      raise ActiveRecord::Rollback unless saved
    end

    if saved
      redirect_to(@comic, notice: "Quadrinho atualizado com sucesso.", status: :see_other)
    else
      render_comic_form(:edit)
    end
  end

  # DELETE /comics/1
  def destroy
    @comic.destroy!

    redirect_to(comics_path, notice: "Quadrinho foi deletado com sucesso.", status: :see_other)
  end

  private

  def export_comic(comic)
    {
      title: comic.title,
      page_count: comic.page_count,
      collection_name: comic.collection&.name,
      published_year: comic.published_year,
      author_names: comic.authors.map(&:name),
      character_names: comic.characters.map(&:name),
      publisher_name: comic.publisher.name,
      publication_type_name: comic.publication_type.name,
      book_binding_name: comic.book_binding.name,
      paper_type_name: comic.paper_type.name,
      link_guia_dos_quadrinhos: comic.link_guia_dos_quadrinhos,
      story_count: comic.story_count,
      owned: comic.owned_by?(current_user),
      read_dates: comic.readings
        .select { |reading| reading.user_id == current_user.id && reading.read_at.present? }
        .sort_by(&:read_at)
        .map { |reading| reading.read_at.to_date.iso8601 },
      issue_number: comic.issue_number,
      issue_title: comic.issue_title,
    }
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_comic
    scope = Comic.friendly
    if action_name == "show"
      scope = scope
        .includes(
          :authors,
          :characters,
          :publisher,
          :publication_type,
          :book_binding,
          :paper_type,
          :collection,
          :user_comics,
        )
        .with_attached_cover_image
    end

    @comic = scope.find(params[:id])
  end

  def export_comics_scope
    Comic.visible_to(current_user)
  end

  def load_comic_form
    @authors = Author.order(:name)
    @characters = Character.order(:name)
    @publishers = Publisher.order(:name)
    @publication_types = PublicationType.order(:name)
    @book_bindings = BookBinding.order(:name)
    @paper_types = PaperType.order(:name)
    @collections = Collection.order(:name)
    @user_readings = if @comic.persisted?
      @comic.readings_for(current_user).order(:read_at)
    else
      @comic.readings.select { |reading| reading.user_id.nil? || reading.user_id == current_user.id }
    end
    @new_reading = @comic.readings.build(user: current_user)
  end

  def render_comic_form(template)
    load_comic_form
    render(template, status: :unprocessable_content)
  end

  # Only allow a list of trusted parameters through.
  def comic_params
    permitted = params.require(:comic).permit(
      :title,
      :page_count,
      :published_year,
      :publisher_id,
      :publication_type_id,
      :book_binding_id,
      :paper_type_id,
      :collection_id,
      :cover_image,
      :link_guia_dos_quadrinhos,
      :story_count,
      :issue_number,
      :issue_title,
      readings_attributes: [:id, :read_at, :_destroy],
      author_ids: [],
      character_ids: [],
    )
    filter_readings_attributes!(permitted)
    permitted
  end
end
