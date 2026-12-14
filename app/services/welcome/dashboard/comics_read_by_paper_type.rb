# frozen_string_literal: true

module Welcome
  module Dashboard
    class ComicsReadByPaperType
      include Interactor
      include DashboardData

      LIMIT = 7

      def call
        counts = Hash.new(0)

        dashboard_readings.each do |reading|
          counts[reading.comic.paper_type.name] += 1
        end

        ranked = counts.sort_by { |name, count| [-count, name] }.first(LIMIT)

        context.read_comics_paper_types = ranked.map(&:first)
        context.read_comics_count_by_paper_type = ranked.map(&:last)
      end
    end
  end
end
