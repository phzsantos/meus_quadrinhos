# frozen_string_literal: true

module Welcome
  module Dashboard
    class ComicsReadByDayComparison
      include Interactor
      include DashboardData

      def call
        reference_date = context.reference_date || Time.current.to_date
        current_month_start = reference_date.beginning_of_month
        current_month_end = reference_date.end_of_month
        previous_month_start = (reference_date - 1.month).beginning_of_month
        previous_month_end = (reference_date - 1.month).end_of_month

        current_grouped = readings_by_day(current_month_start, current_month_end)
        previous_grouped = readings_by_day(previous_month_start, previous_month_end)

        max_day = [current_month_end.day, previous_month_end.day].max
        days = (1..max_day).to_a

        context.read_comics_comparison_days = days
        context.read_comics_count_by_day_current =
          daily_counts(days, current_grouped, current_month_end.day)
        context.read_comics_count_by_day_previous =
          daily_counts(days, previous_grouped, previous_month_end.day)
        context.read_comics_comparison_current_label = I18n.l(current_month_start, format: :month_year)
        context.read_comics_comparison_previous_label = I18n.l(previous_month_start, format: :month_year)
      end

      private

      def readings_by_day(start_date, end_date)
        dashboard_readings
          .select { |reading| reading.read_at.between?(start_date, end_date) }
          .group_by { |reading| reading.read_at.day }
      end

      def daily_counts(days, grouped, days_in_month)
        days.map do |day|
          next 0 if day > days_in_month

          grouped[day]&.count || 0
        end
      end
    end
  end
end
