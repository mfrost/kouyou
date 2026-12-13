# frozen_string_literal: true

module Views
  module Kouyou
    # A post's tags as links.
    class TagList
      include ::Kouyou::Component

      def initialize(tags:) = @tags = tags

      def children
        ul(class: "tags", "aria-label": "Tags")[
          @tags.map { |tag| li[a(href: "/tags/#{tag.slug}", class: "tag", rel: "tag")[tag.name]] }
        ]
      end
    end
  end
end
