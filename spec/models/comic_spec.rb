# frozen_string_literal: true

require "rails_helper"

RSpec.describe(Comic, type: :model) do
  subject(:comic) { build(:comic) }

  describe "validations" do
    it { is_expected.to(validate_presence_of(:title)) }
    it { is_expected.to(validate_presence_of(:page_count)) }
    it { is_expected.to(validate_presence_of(:published_year)) }
    it { is_expected.to(validate_presence_of(:story_count)) }
    it { is_expected.to(validate_presence_of(:authors)) }
    it { is_expected.to(validate_presence_of(:characters)) }
    it { is_expected.to(validate_presence_of(:issue_number)) }

    it do
      is_expected.to(validate_uniqueness_of(:title)
        .scoped_to(:issue_number, :published_year)
        .case_insensitive)
    end

    it do
      is_expected.to(validate_numericality_of(:page_count)
        .is_greater_than(0))
    end

    it do
      is_expected.to(validate_numericality_of(:published_year)
        .only_integer)
    end

    it do
      is_expected.to(validate_numericality_of(:story_count)
        .only_integer
        .is_greater_than(0))
    end

    it do
      is_expected.to(validate_numericality_of(:issue_number)
        .only_integer)
    end
  end

  describe "associations" do
    it { is_expected.to(belong_to(:publisher)) }
    it { is_expected.to(belong_to(:publication_type)) }
    it { is_expected.to(belong_to(:book_binding)) }
    it { is_expected.to(belong_to(:paper_type)) }
    it { is_expected.to(belong_to(:collection).optional) }

    it { is_expected.to(have_many(:comic_authors).dependent(:destroy)) }
    it { is_expected.to(have_many(:authors).through(:comic_authors)) }

    it { is_expected.to(have_many(:comic_characters).dependent(:destroy)) }
    it { is_expected.to(have_many(:characters).through(:comic_characters)) }

    it { is_expected.to(have_many(:readings).dependent(:destroy)) }
    it { is_expected.to(have_many(:user_comics).dependent(:destroy)) }
    it { is_expected.to(have_many(:owners).through(:user_comics).source(:user)) }

    it "orders authors and characters by name" do
      comic = create(
        :comic,
        authors: [create(:author, name: "Grant Morrison"), create(:author, name: "Alan Moore")],
        characters: [create(:character, name: "Batman"), create(:character, name: "Alfred")],
      )
      loaded = Comic.includes(:authors, :characters).find(comic.id)

      expect(comic.reload.authors.map(&:name)).to(eq(["Alan Moore", "Grant Morrison"]))
      expect(comic.characters.map(&:name)).to(eq(["Alfred", "Batman"]))
      expect(loaded.authors.map(&:name)).to(eq(["Alan Moore", "Grant Morrison"]))
      expect(loaded.characters.map(&:name)).to(eq(["Alfred", "Batman"]))
    end
  end

  describe "#owned_by? and #read_by?" do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }
    let(:comic) { create(:comic) }

    it "returns false when the user does not own or read the comic" do
      expect(comic.owned_by?(user)).to(be(false))
      expect(comic.read_by?(user)).to(be(false))
    end

    it "returns true when the user owns the comic" do
      create(:user_comic, user: user, comic: comic)

      expect(comic.owned_by?(user)).to(be(true))
      expect(comic.owned_by?(other_user)).to(be(false))
    end

    it "returns true when the user has a reading" do
      create(:reading, user: user, comic: comic)

      expect(comic.read_by?(user)).to(be(true))
      expect(comic.read_by?(other_user)).to(be(false))
    end
  end

  describe ".visible_to" do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }
    let!(:owned_comic) { create(:comic, title: "Owned Comic") }
    let!(:read_comic) { create(:comic, title: "Read Comic") }
    let!(:both_comic) { create(:comic, title: "Both Comic") }
    let!(:hidden_comic) { create(:comic, title: "Hidden Comic") }

    before do
      create(:user_comic, user: user, comic: owned_comic)
      create(:reading, user: user, comic: read_comic)
      create(:user_comic, user: user, comic: both_comic)
      create(:reading, user: user, comic: both_comic)
      create(:user_comic, user: other_user, comic: hidden_comic)
      create(:reading, user: other_user, comic: hidden_comic)
    end

    it "includes comics the user owns or has read" do
      expect(described_class.visible_to(user)).to(contain_exactly(owned_comic, read_comic, both_comic))
    end

    it "returns none when user is blank" do
      expect(described_class.visible_to(nil)).to(be_empty)
    end

    it "returns every comic when the user is an admin" do
      admin = create(:user, :admin)

      expect(described_class.visible_to(admin)).to(contain_exactly(
        owned_comic,
        read_comic,
        both_comic,
        hidden_comic,
      ))
    end
  end

  describe ".ordered_by_last_reading_for" do
    let(:user) { create(:user) }
    let!(:older_read) { create(:comic) }
    let!(:newer_read) { create(:comic) }
    let!(:same_day_older) { create(:comic, created_at: Time.zone.local(2020, 1, 1)) }
    let!(:same_day_newer) { create(:comic, created_at: Time.zone.local(2021, 1, 1)) }
    let!(:unread) { create(:comic) }

    before do
      create(:reading, user: user, comic: older_read, read_at: Date.new(2024, 1, 1))
      create(:reading, user: user, comic: newer_read, read_at: Date.new(2024, 1, 2))
      create(:reading, user: user, comic: newer_read, read_at: Date.new(2024, 6, 1))
      create(:reading, comic: older_read, read_at: Date.new(2025, 12, 1))
      create(:reading, user: user, comic: same_day_older, read_at: Date.new(2024, 3, 1))
      create(:reading, user: user, comic: same_day_newer, read_at: Date.new(2024, 3, 1))
      create(:user_comic, user: user, comic: unread)
    end

    it "orders by the user's latest reading and leaves unread comics last" do
      ordered = described_class.ordered_by_last_reading_for(user).where(
        id: [older_read, newer_read, same_day_older, same_day_newer, unread],
      )

      expect(ordered).to(eq([newer_read, same_day_newer, same_day_older, older_read, unread]))
    end
  end

  describe "friendly_id" do
    context "when comic has no collection" do
      it "generates slug from title and published_year" do
        comic = create(:comic, title: "Watchmen", collection: nil)

        expect(comic.slug).to(eq("watchmen-2020"))
      end

      it "updates slug when title changes" do
        comic = create(:comic, title: "Watchmen", collection: nil)

        comic.update!(title: "V for Vendetta")

        expect(comic.slug).to(eq("v-for-vendetta-2020"))
      end
    end

    context "when comic belongs to a collection" do
      it "generates slug from title, issue_number and published_year" do
        comic = create(:comic, title: "Tex Willer", issue_number: 1, published_year: 2020)

        expect(comic.slug).to(eq("tex-willer-1-2020"))
      end

      it "updates slug when title changes" do
        comic = create(:comic, title: "Tex Willer", issue_number: 1, published_year: 2020)

        comic.update!(title: "Zagor")

        expect(comic.slug).to(eq("zagor-1-2020"))
      end
    end

    it "updates slug when a collection is added" do
      comic = create(:comic, title: "Tex Willer", issue_number: 1, published_year: 2020, collection: nil)
      collection = create(:collection)

      comic.update!(collection: collection)

      expect(comic.slug).to(eq("tex-willer-1-2020"))
    end

    it "updates slug when the collection is removed" do
      comic = create(:comic, title: "Tex Willer", issue_number: 1, published_year: 2020)

      comic.update!(collection: nil)

      expect(comic.slug).to(eq("tex-willer-2020"))
    end
  end

  describe "callbacks" do
    it "removes blank ids before validation" do
      author = create(:author)

      comic = build(:comic)
      comic.author_ids = ["", author.id]

      comic.valid?

      expect(comic.author_ids).to(eq([author.id]))
    end
  end

  describe "#dated_readings_for" do
    let(:user) { create(:user) }
    let(:comic) { create(:comic) }

    before do
      create(:reading, user: user, comic: comic, read_at: Date.new(2025, 10, 8))
      create(:reading, user: user, comic: comic, read_at: Date.new(2024, 1, 2))
      create(:reading, comic: comic, read_at: Date.new(2023, 5, 1))
    end

    it "returns the user's readings ordered by date" do
      comic.reload

      expect(comic.dated_readings_for(user).map(&:read_at)).to(eq([Date.new(2024, 1, 2), Date.new(2025, 10, 8)]))
    end

    it "returns the same readings when they are already loaded" do
      loaded = Comic.includes(:readings).find(comic.id)

      expect(loaded.dated_readings_for(user).map(&:read_at)).to(eq([Date.new(2024, 1, 2), Date.new(2025, 10, 8)]))
    end

    it "returns no readings when the user is blank" do
      expect(comic.dated_readings_for(nil)).to(eq([]))
    end
  end

  describe "#export_attributes" do
    let(:user) { create(:user) }
    let(:comic) do
      create(
        :comic,
        collection: nil,
        issue_title: "Capa",
        link_guia_dos_quadrinhos: "http://example.com/edicao",
      )
    end

    before do
      create(:reading, user: user, comic: comic, read_at: Date.new(2025, 10, 8))
      create(:reading, user: user, comic: comic, read_at: Date.new(2024, 1, 2))
      create(:reading, comic: comic, read_at: Date.new(2023, 5, 1))
      create(:user_comic, user: user, comic: comic)
    end

    it "builds the seed payload from readings loaded in a query" do
      comic.reload
      payload = comic.export_attributes(user)

      expect(payload).to(include(
        collection_name: nil,
        issue_title: "Capa",
        link_guia_dos_quadrinhos: "http://example.com/edicao",
        owned: true,
        read_dates: ["2024-01-02", "2025-10-08"],
      ))
    end

    it "builds read dates from readings already in memory" do
      loaded = Comic.includes(:readings, :user_comics).find(comic.id)

      expect(loaded.export_attributes(user)).to(include(
        owned: true,
        read_dates: ["2024-01-02", "2025-10-08"],
      ))
    end
  end

  describe "readings nested attributes" do
    it "ignores blank reading" do
      comic = create(:comic)

      comic.update(
        readings_attributes: [
          { read_at: nil },
        ],
      )

      expect(comic.readings.count).to(eq(0))
    end

    it "removes reading when _destroy is 1" do
      comic = create(:comic)
      reading = create(:reading, comic: comic)

      comic.update(
        readings_attributes: [
          { id: reading.id, _destroy: "1" },
        ],
      )

      expect(comic.readings.reload).to(be_empty)
    end
  end
end
