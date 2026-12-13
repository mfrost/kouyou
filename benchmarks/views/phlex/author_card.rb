# frozen_string_literal: true

module Views
  module Phlex
    # The author of a post, with their avatar and bio.
    class AuthorCard < ::Phlex::HTML
      def initialize(author:) = @author = author

      def view_template
        aside(class: "author-card") do
          img(src: @author.avatar_url, alt: "", width: 64, height: 64)
          div do
            p(class: "author-name") { a(href: "/authors/#{@author.handle}") { @author.name } }
            p(class: "author-bio") { @author.bio }
          end
        end
      end
    end
  end
end
