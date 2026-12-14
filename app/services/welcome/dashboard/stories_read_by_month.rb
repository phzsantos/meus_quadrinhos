# frozen_string_literal: true

module Welcome
  module Dashboard
    class StoriesReadByMonth
      include Interactor
      include DashboardData

      def call
        grouped = period_readings.group_by { |r| r.read_at.beginning_of_month }

        months = grouped.keys.sort

        context.read_stories_months = months
        context.read_stories_count_by_month =
          months.map do |month|
            grouped[month].sum { |r| r.comic.story_count.to_i }
          end
      end
    end
  end
end
