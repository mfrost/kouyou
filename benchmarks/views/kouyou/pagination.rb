# frozen_string_literal: true

module Views
  module Kouyou
    # Links to each page of a list.
    class Pagination
      include ::Kouyou::Component

      def initialize(current:, total:, path:)
        @current = current
        @total = total
        @path = path
      end

      def children
        nav(class: "pagination", "aria-label": "Pagination")[
          ul[(1..@total).map { |page| page_link(page) }]
        ]
      end

      private

      def page_link(page)
        current = page == @current
        li[
          a(href: "#{@path}?page=#{page}", class: ["page", ("current" if current)],
            "aria-current": ("page" if current))[page.to_s]
        ]
      end
    end
  end
end
