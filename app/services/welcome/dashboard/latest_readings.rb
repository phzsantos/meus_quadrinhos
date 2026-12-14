# frozen_string_literal: true

module Welcome
  module Dashboard
    class LatestReadings
      include Interactor
      include DashboardData

      def call
        context.latest_readings = dashboard_readings
          .sort_by { |reading| [reading.read_at, reading.created_at] }
          .reverse
          .first(6)
      end
    end
  end
end
