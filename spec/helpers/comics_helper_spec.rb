# frozen_string_literal: true

require "rails_helper"

RSpec.describe(ComicsHelper, type: :helper) do
  describe "#comic_read_dates" do
    let(:user) { create(:user) }
    let(:comic) { create(:comic) }

    it "joins the user's reading dates" do
      create(:reading, user: user, comic: comic, read_at: Date.new(2025, 10, 8))
      create(:reading, user: user, comic: comic, read_at: Date.new(2024, 1, 2))

      expect(helper.comic_read_dates(comic, user)).to(eq("02/01/2024, 08/10/2025"))
    end

    it "returns an empty string when the user has no readings" do
      expect(helper.comic_read_dates(comic, user)).to(eq(""))
    end
  end
end
