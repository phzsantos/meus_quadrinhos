# frozen_string_literal: true

class EngineRoomsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  def show
    @stats = [
      { label: t(".comics"), count: Comic.count, path: comics_path },
      { label: t(".collections"), count: Collection.count, path: collections_path },
      { label: t(".authors"), count: Author.count, path: authors_path },
      { label: t(".characters"), count: Character.count, path: characters_path },
      { label: t(".publishers"), count: Publisher.count, path: publishers_path },
      { label: t(".book_bindings"), count: BookBinding.count, path: book_bindings_path },
      { label: t(".paper_types"), count: PaperType.count, path: paper_types_path },
      { label: t(".publication_types"), count: PublicationType.count, path: publication_types_path },
    ]
    @users = User.order(admin: :desc, username: :asc).page(params[:page]).per(20)
  end
end
