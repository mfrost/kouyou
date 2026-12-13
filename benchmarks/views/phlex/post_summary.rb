# frozen_string_literal: true

module Views
  module Phlex
    # A post in a list: title, byline, excerpt and tags.
    class PostSummary < ::Phlex::HTML
      def initialize(post:) = @post = post

      def view_template
        article(class: "post-summary", id: "post-#{@post.id}") do
          h2 { a(href: path) { @post.title } }
          render Byline.new(author: @post.author, published_on: @post.published_on)
          p(class: "excerpt") { @post.excerpt }
          render TagList.new(tags: @post.tags)
          a(href: path, class: "read-more", "aria-label": "Read more: #{@post.title}") { "Read more" }
        end
      end

      private

      def path = "/posts/#{@post.slug}"
    end
  end
end
