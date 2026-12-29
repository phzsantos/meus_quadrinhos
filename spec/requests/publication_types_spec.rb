# frozen_string_literal: true

require "rails_helper"

RSpec.describe("PublicationTypes", type: :request) do
  let(:user) { create(:user) }
  let(:admin) { create(:user, :admin) }

  describe "GET /publication_types" do
    before { sign_in user }

    it "returns success" do
      get publication_types_path
      expect(response).to(have_http_status(:ok))
    end

    it "lists only publication types with comics visible to the user" do
      visible_type = create(:publication_type, name: "Visible Type")
      hidden_type = create(:publication_type, name: "Hidden Type")
      visible_comic = create(:comic, publication_type: visible_type, title: "Type Owned")
      create(:comic, publication_type: hidden_type, title: "Type Hidden")
      create(:user_comic, user: user, comic: visible_comic)

      get publication_types_path

      expect(response.body).to(include("Visible Type"))
      expect(response.body).not_to(include("Hidden Type"))
    end

    it "filters publication types by name" do
      hq = create(:publication_type, name: "HQ")
      manga = create(:publication_type, name: "Mangá")
      hq_comic = create(:comic, publication_type: hq, title: "HQ Comic")
      manga_comic = create(:comic, publication_type: manga, title: "Mangá Comic")
      create(:user_comic, user: user, comic: hq_comic)
      create(:user_comic, user: user, comic: manga_comic)

      get publication_types_path, params: { q: "hq" }

      expect(response.body).to(include("HQ"))
      expect(response.body).not_to(include("Mangá"))
      expect(response.body).to(include('value="hq"'))
      expect(response.body).to(include('id="publication_types"'))
    end

    it "shows an empty message when the search has no matches" do
      publication_type = create(:publication_type, name: "HQ")
      comic = create(:comic, publication_type: publication_type)
      create(:user_comic, user: user, comic: comic)

      get publication_types_path, params: { q: "manga" }

      expect(response.body).to(include("Nenhum tipo encontrado."))
    end

    it "keeps the search query in pagination links" do
      21.times do |index|
        publication_type = create(:publication_type, name: "Graphic #{index}")
        comic = create(:comic, publication_type: publication_type)
        create(:user_comic, user: user, comic: comic)
      end
      create(:publication_type, name: "Mangá")

      get publication_types_path, params: { q: "graphic" }

      expect(response.body).to(include("page=2"))
      expect(response.body).to(match(/q=graphic[^"]*page=2|page=2[^"]*q=graphic/))
    end
  end

  describe "GET /publication_types as admin" do
    before { sign_in admin }

    it "shows the add publication type link with the model name" do
      get publication_types_path

      expect(response.body).to(include("Adicionar Tipo de HQ"))
    end

    it "lists every publication type" do
      owned_type = create(:publication_type, name: "Owned Type")
      create(:publication_type, name: "Catalog Type")
      create(:publication_type, name: "Unused Type")
      owned_comic = create(:comic, publication_type: owned_type)
      create(:user_comic, user: admin, comic: owned_comic)

      get publication_types_path

      expect(response.body).to(include("Owned Type"))
      expect(response.body).to(include("Catalog Type"))
      expect(response.body).to(include("Unused Type"))
    end
  end

  describe "GET /publication_types/:id" do
    before { sign_in user }

    it "returns success" do
      publication_type = create(:publication_type)

      get publication_type_path(publication_type)
      expect(response).to(have_http_status(:ok))
    end

    it "shows only comics the user owns or has read" do
      publication_type = create(:publication_type, name: "Graphic Novel")
      owned_comic = create(:comic, publication_type: publication_type, title: "Owned By Type")
      read_comic = create(:comic, publication_type: publication_type, title: "Read By Type")
      hidden_comic = create(:comic, publication_type: publication_type, title: "Hidden By Type")
      create(:user_comic, user: user, comic: owned_comic)
      create(:reading, user: user, comic: read_comic)

      get publication_type_path(publication_type)

      expect(response.body).to(include(ApplicationController.helpers.comic_display_title(owned_comic)))
      expect(response.body).to(include(ApplicationController.helpers.comic_display_title(read_comic)))
      expect(response.body).not_to(include(ApplicationController.helpers.comic_display_title(hidden_comic)))
    end
  end

  describe "GET /publication_types/:id as admin" do
    before { sign_in admin }

    it "shows every comic of the publication type" do
      publication_type = create(:publication_type, name: "Graphic Novel")
      owned_comic = create(:comic, publication_type: publication_type, title: "Owned By Type")
      hidden_comic = create(:comic, publication_type: publication_type, title: "Hidden By Type")
      create(:user_comic, user: admin, comic: owned_comic)

      get publication_type_path(publication_type)

      expect(response.body).to(include(ApplicationController.helpers.comic_display_title(owned_comic)))
      expect(response.body).to(include(ApplicationController.helpers.comic_display_title(hidden_comic)))
    end
  end

  describe "GET /publication_types/new" do
    context "as regular user" do
      before { sign_in user }

      it "blocks access" do
        get new_publication_type_path
        expect(response).to(redirect_to(root_path))
      end
    end

    context "as admin" do
      before { sign_in admin }

      it "allows access" do
        get new_publication_type_path
        expect(response).to(have_http_status(:ok))
      end
    end
  end

  describe "GET /publication_types/:id/edit" do
    let(:publication_type) { create(:publication_type) }

    context "as regular user" do
      before { sign_in user }

      it "blocks access" do
        get edit_publication_type_path(publication_type)
        expect(response).to(redirect_to(root_path))
      end
    end

    context "as admin" do
      before { sign_in admin }

      it "allows access" do
        get edit_publication_type_path(publication_type)
        expect(response).to(have_http_status(:ok))
      end
    end
  end

  describe "POST /publication_types" do
    context "as regular user" do
      before { sign_in user }

      it "does not create publication type" do
        expect do
          post(publication_types_path, params: {
            publication_type: { name: "Graphic Novel" },
          })
        end.not_to(change(PublicationType, :count))

        expect(response).to(redirect_to(root_path))
      end
    end

    context "as admin" do
      before { sign_in admin }

      context "with valid parameters" do
        it "creates a publication type" do
          expect do
            post(publication_types_path, params: {
              publication_type: { name: "Graphic Novel" },
            })
          end.to(change(PublicationType, :count).by(1))

          expect(response).to(redirect_to(publication_type_path(PublicationType.last)))
        end
      end

      context "with invalid parameters" do
        it "does not create and renders new" do
          expect do
            post(publication_types_path, params: {
              publication_type: { name: "" },
            })
          end.not_to(change(PublicationType, :count))

          expect(response).to(have_http_status(:unprocessable_content))
        end
      end
    end
  end

  describe "PATCH /publication_types/:id" do
    let(:publication_type) { create(:publication_type, name: "Old Type") }

    context "as regular user" do
      before { sign_in user }

      it "does not update" do
        patch publication_type_path(publication_type), params: {
          publication_type: { name: "New Type" },
        }

        expect(response).to(redirect_to(root_path))
        expect(publication_type.reload.name).to(eq("Old Type"))
      end
    end

    context "as admin" do
      before { sign_in admin }

      context "with valid parameters" do
        it "updates the publication type" do
          patch publication_type_path(publication_type), params: {
            publication_type: { name: "New Type" },
          }

          expect(response).to(redirect_to(publication_type_path(publication_type.reload)))
          expect(publication_type.reload.name).to(eq("New Type"))
        end
      end

      context "with invalid parameters" do
        it "does not update and renders edit" do
          patch publication_type_path(publication_type), params: {
            publication_type: { name: "" },
          }

          expect(response).to(have_http_status(:unprocessable_content))
          expect(publication_type.reload.name).to(eq("Old Type"))
        end
      end
    end
  end

  describe "DELETE /publication_types/:id" do
    let!(:publication_type) { create(:publication_type) }

    context "as regular user" do
      before { sign_in user }

      it "does not remove" do
        expect do
          delete(publication_type_path(publication_type))
        end.not_to(change(PublicationType, :count))

        expect(response).to(redirect_to(root_path))
      end
    end

    context "as admin" do
      before { sign_in admin }

      it "removes the publication type" do
        expect do
          delete(publication_type_path(publication_type))
        end.to(change(PublicationType, :count).by(-1))

        expect(response).to(redirect_to(publication_types_path))
      end

      it "does not remove the publication type when it has associated comics" do
        create(:comic, publication_type: publication_type)

        expect do
          delete(publication_type_path(publication_type))
        end.not_to(change(PublicationType, :count))

        expect(response).to(redirect_to(publication_types_path))
      end
    end
  end

  describe "GET /publication_types/export" do
    context "as regular user" do
      before { sign_in user }

      it "blocks access" do
        get export_publication_types_path
        expect(response).to(redirect_to(root_path))
      end
    end

    context "as admin" do
      before { sign_in admin }

      it "exports publication types as JSON array of names" do
        create(:publication_type, name: "Mangá")
        create(:publication_type, name: "HQ")

        get export_publication_types_path

        expect(response).to(have_http_status(:ok))
        expect(response.parsed_body).to(eq(["Mangá", "HQ"]))
      end
    end
  end
end
