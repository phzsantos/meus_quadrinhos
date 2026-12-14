# frozen_string_literal: true

module Welcome
  module Dashboard
    module DashboardData
      private

      def dashboard_readings
        if context.dashboard_readings.nil?
          context.dashboard_readings = DataSource.readings_for(context.user)
        end

        context.dashboard_readings
      end

      def dashboard_owned_comics
        if context.dashboard_owned_comics.nil?
          context.dashboard_owned_comics = DataSource.owned_comics_for(context.user)
        end

        context.dashboard_owned_comics
      end

      def period_readings
        return dashboard_readings if context.start_date.blank?

        start_date = context.start_date.to_date
        end_date = context.end_date.to_date
        dashboard_readings.select { |reading| reading.read_at.between?(start_date, end_date) }
      end
    end
  end
end
