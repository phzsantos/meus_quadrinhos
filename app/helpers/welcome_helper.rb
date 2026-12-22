# frozen_string_literal: true

module WelcomeHelper
  def reading_activity_day_labels
    t("welcome.reading_activity.day_labels")
  end

  def reading_activity_month_name(month)
    return if month.blank?

    t("date.abbr_month_names")[month]
  end

  def reading_activity_summary(total)
    key = case total
    when 0 then "none_html"
    when 1 then "one_html"
    else "other_html"
    end

    t("welcome.reading_activity.summary.#{key}", count: total)
  end

  def reading_activity_tooltip(day)
    key = case day[:count]
    when 0 then "none_html"
    when 1 then "one_html"
    else "other_html"
    end

    t(
      "welcome.reading_activity.tooltip.#{key}",
      count: day[:count],
      date: l(day[:date], format: :long),
    )
  end
end
