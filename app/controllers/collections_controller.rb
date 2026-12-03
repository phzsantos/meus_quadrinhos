# frozen_string_literal: true

class CollectionsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_collection, only: [:show, :edit, :update, :destroy]

  # GET /collections
  def index
    @collections = Collection.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /collections/1
  def show
    @comics = @collection.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /collections/new
  def new
    @collection = Collection.new
  end

  # GET /collections/1/edit
  def edit
  end

  def export
    collections = Collection.order(:created_at)

    render(json: collections.map { |collection| export_collection(collection) })
  end

  # POST /collections
  def create
    @collection = Collection.new(collection_params)

    if @collection.save
      redirect_to(@collection, notice: "Coleção criada com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /collections/1
  def update
    if @collection.update(collection_params)
      redirect_to(@collection, notice: "Coleção atualizada com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /collections/1
  def destroy
    @collection.destroy!

    redirect_to(collections_path, notice: "Coleção foi deletada com sucesso.", status: :see_other)
  end

  private

  def export_collection(collection)
    {
      name: collection.name,
      link_guia_dos_quadrinhos: collection.link_guia_dos_quadrinhos,
    }
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_collection
    @collection = Collection.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def collection_params
    params.require(:collection).permit(
      :name,
      :link_guia_dos_quadrinhos,
    )
  end
end
