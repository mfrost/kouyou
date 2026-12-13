# frozen_string_literal: true

module Views
  module Phlex
    # A post's tags as links.
    class TagList < ::Phlex::HTML
      def initialize(tags:) = @tags = tags

      def view_template
        ul(class: "tags", "aria-label": "Tags") do
          @tags.each { |tag| li { a(href: "/tags/#{tag.slug}", class: "tag", rel: "tag") { tag.name } } }
        end
      end
    end
  end
end
