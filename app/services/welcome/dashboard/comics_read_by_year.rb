# frozen_string_literal: true

module Welcome
  module Dashboard
    class ComicsReadByYear
      include Interactor
      include DashboardData

      def call
        grouped = dashboard_readings.group_by { |r| r.read_at.year }

        years = grouped.keys.sort

        context.read_comics_years = years
        context.read_comics_count_by_year =
          years.map { |year| grouped[year].count }
      end
    end
  end
end
