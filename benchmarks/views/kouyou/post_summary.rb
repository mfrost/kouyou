# frozen_string_literal: true

module Views
  module Kouyou
    # A post in a list: title, byline, excerpt and tags.
    class PostSummary
      include ::Kouyou::Component

      alias_component :byline, Byline
      alias_component :tag_list, TagList

      def initialize(post:) = @post = post

      def children
        article(class: "post-summary", id: "post-#{@post.id}")[
          h2[a(href: path)[@post.title]],
          byline(author: @post.author, published_on: @post.published_on),
          p(class: "excerpt")[@post.excerpt],
          tag_list(tags: @post.tags),
          a(href: path, class: "read-more", "aria-label": "Read more: #{@post.title}")["Read more"]
        ]
      end

      private

      def path = "/posts/#{@post.slug}"
    end
  end
end
