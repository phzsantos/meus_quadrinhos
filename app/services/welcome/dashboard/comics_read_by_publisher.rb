# frozen_string_literal: true

module Welcome
  module Dashboard
    class ComicsReadByPublisher
      include Interactor
      include DashboardData

      LIMIT = 7

      def call
        counts = Hash.new(0)

        dashboard_readings.each do |reading|
          counts[reading.comic.publisher.name] += 1
        end

        ranked = counts.sort_by { |name, count| [-count, name] }.first(LIMIT)

        context.read_comics_publishers = ranked.map(&:first)
        context.read_comics_count_by_publisher = ranked.map(&:last)
      end
    end
  end
end
