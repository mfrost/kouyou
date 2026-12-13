# frozen_string_literal: true

module Views
  module Kouyou
    # The author of a post, with their avatar and bio.
    class AuthorCard
      include ::Kouyou::Component

      def initialize(author:) = @author = author

      def children
        aside(class: "author-card")[
          img(src: @author.avatar_url, alt: "", width: 64, height: 64),
          div[
            p(class: "author-name")[a(href: "/authors/#{@author.handle}")[@author.name]],
            p(class: "author-bio")[@author.bio]
          ]
        ]
      end
    end
  end
end
