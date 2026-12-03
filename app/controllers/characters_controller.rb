# frozen_string_literal: true

class CharactersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!, except: [:index, :show]
  before_action :set_character, only: [:show, :edit, :update, :destroy]

  # GET /characters
  def index
    @characters = Character.with_comics_visible_to(current_user)
      .matching_query(params[:q])
      .with_visible_comics_count(current_user)
      .order(:name)
      .page(params[:page])
      .per(20)
  end

  # GET /characters/1
  def show
    @comics = @character.comics.visible_to(current_user)
      .with_attached_cover_image
      .includes(:collection)
      .order(:title, :issue_number)
      .page(params[:page])
      .per(18)
  end

  # GET /characters/new
  def new
    @character = Character.new
  end

  # GET /characters/1/edit
  def edit
  end

  def export
    characters = Character.order(:created_at)

    render(json: characters.map { |character| export_character(character) })
  end

  # POST /characters
  def create
    @character = Character.new(character_params)

    if @character.save
      redirect_to(@character, notice: "Personagem criado com sucesso.")
    else
      render(:new, status: :unprocessable_content)
    end
  end

  # PATCH/PUT /characters/1
  def update
    if @character.update(character_params)
      redirect_to(@character, notice: "Personagem atualizado com sucesso.", status: :see_other)
    else
      render(:edit, status: :unprocessable_content)
    end
  end

  # DELETE /characters/1
  def destroy
    if @character.destroy
      redirect_to(
        characters_path,
        notice: "Personagem foi deletado com sucesso.",
        status: :see_other,
      )
    else
      redirect_to(
        characters_path,
        alert: @character.errors.full_messages.to_sentence,
        status: :see_other,
      )
    end
  end

  private

  def export_character(character)
    character.name
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_character
    @character = Character.friendly.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def character_params
    params.require(:character).permit(:name)
  end
end
