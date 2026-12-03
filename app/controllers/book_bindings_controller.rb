# frozen_string_literal: true

class BookBindingsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_book_binding, only: [:show, :edit, :update, :destroy]

  # GET /book_bindings
  def index
    @book_bindings = BookBinding.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /book_bindings/1
  def show
    @comics = @book_binding.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /book_bindings/new
  def new
    @book_binding = BookBinding.new
  end

  # GET /book_bindings/1/edit
  def edit
  end

  def export
    book_bindings = BookBinding.order(:created_at)

    render(json: book_bindings.map { |book_binding| export_book_binding(book_binding) })
  end

  # POST /book_bindings
  def create
    @book_binding = BookBinding.new(book_binding_params)

    if @book_binding.save
      redirect_to(@book_binding, notice: "Encadernação criada com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /book_bindings/1
  def update
    if @book_binding.update(book_binding_params)
      redirect_to(@book_binding, notice: "Encadernação atualizada com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /book_bindings/1
  def destroy
    if @book_binding.destroy
      redirect_to(
        book_bindings_path,
        notice: "Encadernação foi deletada com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        book_bindings_path,
        alert: @book_binding.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_book_binding(book_binding)
    book_binding.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_book_binding
    @book_binding = BookBinding.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def book_binding_params
    params.require(:book_binding).permit(:name)
  end
end
