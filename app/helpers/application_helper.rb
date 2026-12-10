module ApplicationHelper
  class VantageBreadcrumbBuilder < BreadcrumbsOnRails::Breadcrumbs::Builder
    def render
      items = @elements
      if items.empty?
        return @context.content_tag(:span, class: "cur", "aria-current": "page") do
          @context.content_tag(:i, "", class: "bi bi-house-door", "aria-hidden": true) + "Home"
        end
      end

      separator = @context.content_tag(:i, "", class: "bi bi-chevron-right sp", "aria-hidden": true)

      parts = items.each_with_index.map do |element, index|
        name = compute_name(element)
        path = element.path ? compute_path(element) : nil
        is_current = path.nil? || @context.current_page?(path)
        label = index.zero? && name == "Home" ? (@context.content_tag(:i, "", class: "bi bi-house-door", "aria-hidden": true) + name) : name

        if is_current
          @context.content_tag(:span, label, class: "cur", "aria-current": "page")
        else
          @context.link_to(label, path, element.options)
        end
      end

      last_path = items.last&.path ? compute_path(items.last) : nil
      if last_path && !@context.current_page?(last_path)
        page_title = @context.content_for(:title).presence
        parts << @context.content_tag(:span, page_title, class: "cur", "aria-current": "page") if page_title
      end

      @context.safe_join(parts, separator)
    end
  end

  def sidebar_link(label, path, controller, icon)
    active = controller_name == controller
    css = active ? "nav-link active" : "nav-link"
    aria = active ? { current: "page" } : {}

    link_to path, class: css, aria: aria do
      content_tag(:i, "", class: "bi #{icon}", "aria-hidden": true) + content_tag(:span, label)
    end
  end

  def render_vantage_breadcrumbs
    render_breadcrumbs(builder: VantageBreadcrumbBuilder)
  end

  def initials_for(text)
    text.to_s.strip.first.to_s.upcase.presence || "?"
  end
end
