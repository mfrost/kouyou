# frozen_string_literal: true

module Views
  module Kouyou
    # Who wrote a post, and when.
    class Byline
      include ::Kouyou::Component

      def initialize(author:, published_on:)
        @author = author
        @published_on = published_on
      end

      def children
        p(class: "byline")[
          "By ",
          a(href: "/authors/#{@author.handle}", rel: "author")[@author.name],
          " on ",
          time(datetime: @published_on.iso8601)[@published_on.strftime("%B %-d, %Y")]
        ]
      end
    end
  end
end
