# frozen_string_literal: true

class AuthorsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_author, only: [:show, :edit, :update, :destroy]

  # GET /authors
  def index
    @authors = Author.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /authors/1
  def show
    @comics = @author.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /authors/new
  def new
    @author = Author.new
  end

  # GET /authors/1/edit
  def edit
  end

  def export
    authors = Author.order(:created_at)

    render(json: authors.map { |author| export_author(author) })
  end

  # POST /authors
  def create
    @author = Author.new(author_params)

    if @author.save
      redirect_to(@author, notice: "Autor criado com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /authors/1
  def update
    if @author.update(author_params)
      redirect_to(@author, notice: "Autor atualizado com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /authors/1
  def destroy
    if @author.destroy
      redirect_to(
        authors_path,
        notice: "Autor foi deletado com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        authors_path,
        alert: @author.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_author(author)
    author.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_author
    @author = Author.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def author_params
    params.require(:author).permit(:name)
  end
end
