# frozen_string_literal: true

module ComicsHelper
  def comic_read_dates(comic, user)
    comic.dated_readings_for(user).map { |reading| l(reading.read_at) }.join(", ")
  end

  def comic_display_title(comic)
    if comic.collection.present?
      "#{comic.title} n° #{comic.issue_number}"
    else
      comic.title
    end
  end

  def field_hint(text)
    tag.span(class: "relative ml-1 inline-flex items-center align-middle group/hint") do
      safe_join([
        tag.span(
          "(?)",
          class: "cursor-help text-lg leading-none opacity-70",
        ),
        tag.span(
          text,
          class: "pointer-events-none absolute bottom-full left-1/2 z-20 mb-1 hidden -translate-x-1/2 whitespace-nowrap rounded-md bg-black px-2 py-1 text-base text-white shadow-md group-hover/hint:block",
        ),
      ])
    end
  end
end
