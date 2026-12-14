# frozen_string_literal: true

module Welcome
  module Dashboard
    class DataSource
      include Interactor

      COMIC_ASSOCIATIONS = [
        :publisher,
        :publication_type,
        :book_binding,
        :paper_type,
        :collection,
        :authors,
        :characters,
        { cover_image_attachment: :blob },
      ].freeze

      def call
        context.dashboard_readings = self.class.readings_for(context.user)
        context.dashboard_owned_comics = self.class.owned_comics_for(context.user)
      end

      class << self
        def readings_for(user)
          user.readings
            .includes(comic: COMIC_ASSOCIATIONS)
            .where.not(read_at: nil)
            .to_a
        end

        def owned_comics_for(user)
          user.owned_comics.to_a
        end
      end
    end
  end
end
