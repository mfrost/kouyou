# frozen_string_literal: true

module Views
  module Phlex
    # Who wrote a post, and when.
    class Byline < ::Phlex::HTML
      def initialize(author:, published_on:)
        @author = author
        @published_on = published_on
      end

      def view_template
        p(class: "byline") do
          plain "By "
          a(href: "/authors/#{@author.handle}", rel: "author") { @author.name }
          plain " on "
          time(datetime: @published_on.iso8601) { @published_on.strftime("%B %-d, %Y") }
        end
      end
    end
  end
end
