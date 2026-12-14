# frozen_string_literal: true

module Welcome
  module Dashboard
    class CollectionStatistics
      include Interactor
      include DashboardData

      def call
        read_comic_ids = dashboard_readings.map(&:comic_id).to_set

        context.total_collection_comics = dashboard_owned_comics.size
        context.total_unread_comics = dashboard_owned_comics.count do |comic|
          read_comic_ids.exclude?(comic.id)
        end
        context.total_collection_pages = dashboard_owned_comics.sum { |comic| comic.page_count.to_i }
        context.total_collection_stories = dashboard_owned_comics.sum { |comic| comic.story_count.to_i }
      end
    end
  end
end
