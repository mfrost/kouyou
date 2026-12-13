# frozen_string_literal: true

module Views
  module Phlex
    # Links to each page of a list.
    class Pagination < ::Phlex::HTML
      def initialize(current:, total:, path:)
        @current = current
        @total = total
        @path = path
      end

      def view_template
        nav(class: "pagination", "aria-label": "Pagination") do
          ul do
            (1..@total).each do |page|
              current = page == @current
              li do
                a(href: "#{@path}?page=#{page}", class: ["page", ("current" if current)],
                  "aria-current": ("page" if current)) { page.to_s }
              end
            end
          end
        end
      end
    end
  end
end
