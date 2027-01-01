# frozen_string_literal: true

module ApplicationHelper
  def nav_link_to(name, path, controllers:, **options)
    base_classes = "flex justify-center items-center px-3 sm:px-6 py-2 sm:py-3 transition"
    active_classes = "bg-black text-bada"
    inactive_classes = "hover:bg-black/20"

    is_active = controllers.include?(controller_name)
    classes = is_active ? active_classes : inactive_classes

    link_to(name, path, class: "#{base_classes} #{classes}", **options)
  end

  def page_title
    base = t("app_name")
    record = record_page_label
    return "#{record} | #{base}" if record.present?

    new_label = new_page_label
    section = new_label ? current_model_label : t("controllers.#{controller_name}")
    [new_label, section, base].compact.join(" | ")
  end

  def visible_comics_count(resource)
    if resource.has_attribute?(:visible_comics_count)
      resource[:visible_comics_count].to_i
    else
      resource.comics.visible_to(current_user).count
    end
  end

  def current_record
    name = controller_name == "comic_memberships" ? "comic" : controller_name.singularize
    instance_variable_get(:"@#{name}")
  end

  def record_label(resource, fallback: nil)
    return if resource.blank?

    label = resource.is_a?(Comic) ? comic_display_title(resource) : nil
    label.presence || resource.try(:name).presence || resource.try(:title).presence || fallback
  end

  private

  def record_page_label
    return if ["show", "edit", "update"].exclude?(action_name)

    current_record_label
  end

  def new_page_label
    t("actions.new") if ["new", "create"].include?(action_name) && !authentication_page?
  end

  def current_model_label
    t("activerecord.models.#{controller_name.singularize}")
  end

  def authentication_page?
    ["sessions", "registrations", "passwords"].include?(controller_name)
  end

  def current_record_label
    record_label(current_record)
  end
end
