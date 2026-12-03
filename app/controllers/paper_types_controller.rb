# frozen_string_literal: true

class PaperTypesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_paper_type, only: [:show, :edit, :update, :destroy]

  # GET /paper_types
  def index
    @paper_types = PaperType.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /paper_types/1
  def show
    @comics = @paper_type.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /paper_types/new
  def new
    @paper_type = PaperType.new
  end

  # GET /paper_types/1/edit
  def edit
  end

  def export
    paper_types = PaperType.order(:created_at)

    render(json: paper_types.map { |paper_type| export_paper_type(paper_type) })
  end

  # POST /paper_types
  def create
    @paper_type = PaperType.new(paper_type_params)

    if @paper_type.save
      redirect_to(@paper_type, notice: "Tipo de papel criado com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /paper_types/1
  def update
    if @paper_type.update(paper_type_params)
      redirect_to(@paper_type, notice: "Tipo de papel atualizado com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /paper_types/1
  def destroy
    if @paper_type.destroy
      redirect_to(
        paper_types_path,
        notice: "Tipo de papel foi deletado com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        paper_types_path,
        alert: @paper_type.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_paper_type(paper_type)
    paper_type.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_paper_type
    @paper_type = PaperType.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def paper_type_params
    params.require(:paper_type).permit(:name)
  end
end
