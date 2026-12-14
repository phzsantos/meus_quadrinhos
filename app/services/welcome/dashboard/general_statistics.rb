# frozen_string_literal: true

module Welcome
  module Dashboard
    class GeneralStatistics
      include Interactor
      include DashboardData

      def call
        context.total_comics_read = dashboard_readings.size

        context.total_story_count = dashboard_readings.sum { |reading| reading.comic.story_count.to_i }
        context.total_pages_read = dashboard_readings.sum { |reading| reading.comic.page_count.to_i }

        month_start = Time.current.beginning_of_month.to_date
        month_end = Time.current.end_of_month.to_date
        context.comics_read_this_month = dashboard_readings.count do |reading|
          reading.read_at.between?(month_start, month_end)
        end

        reading_days = dashboard_readings.map(&:read_at).to_set

        today = Time.zone.today
        streak_days = 0
        day = today

        while reading_days.include?(day)
          streak_days += 1
          day -= 1.day
        end

        context.current_reading_streak_days = streak_days
      end
    end
  end
end
