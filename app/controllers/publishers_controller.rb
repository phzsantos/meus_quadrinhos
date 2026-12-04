# frozen_string_literal: true

class PublishersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_publisher, only: [:show, :edit, :update, :destroy]

  # GET /publishers
  def index
    @publishers = Publisher.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /publishers/1
  def show
    @comics = @publisher.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /publishers/new
  def new
    @publisher = Publisher.new
  end

  # GET /publishers/1/edit
  def edit
  end

  def export
    publishers = Publisher.order(:created_at)

    render(json: publishers.map { |publisher| export_publisher(publisher) })
  end

  # POST /publishers
  def create
    @publisher = Publisher.new(publisher_params)

    if @publisher.save
      redirect_to(@publisher, notice: "Editora criada com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /publishers/1
  def update
    if @publisher.update(publisher_params)
      redirect_to(@publisher, notice: "Editora atualizada com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /publishers/1
  def destroy
    if @publisher.destroy
      redirect_to(
        publishers_path,
        notice: "Editora foi deletada com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        publishers_path,
        alert: @publisher.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_publisher(publisher)
    publisher.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_publisher
    @publisher = Publisher.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def publisher_params
    params.require(:publisher).permit(:name)
  end
end
