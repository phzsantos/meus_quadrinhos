# frozen_string_literal: true

class PublicationTypesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_publication_type, only: [:show, :edit, :update, :destroy]

  # GET /publication_types
  def index
    @publication_types = PublicationType.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /publication_types/1
  def show
    @comics = @publication_type.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /publication_types/new
  def new
    @publication_type = PublicationType.new
  end

  # GET /publication_types/1/edit
  def edit
  end

  def export
    publication_types = PublicationType.order(:created_at)

    render(json: publication_types.map { |publication_type| export_publication_type(publication_type) })
  end

  # POST /publication_types
  def create
    @publication_type = PublicationType.new(publication_type_params)

    if @publication_type.save
      redirect_to(@publication_type, notice: "Tipo de HQ criado com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /publication_types/1
  def update
    if @publication_type.update(publication_type_params)
      redirect_to(@publication_type, notice: "Tipo de HQ atualizado com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /publication_types/1
  def destroy
    if @publication_type.destroy
      redirect_to(
        publication_types_path,
        notice: "Tipo de HQ foi deletado com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        publication_types_path,
        alert: @publication_type.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_publication_type(publication_type)
    publication_type.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_publication_type
    @publication_type = PublicationType.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def publication_type_params
    params.require(:publication_type).permit(:name)
  end
end
