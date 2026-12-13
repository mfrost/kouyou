# frozen_string_literal: true

module Views
  module Kouyou
    # The blog's front page: the latest posts and links to older pages.
    class PostsIndex
      include ::Kouyou::Component

      alias_component :layout, Layout
      alias_component :post_summary, PostSummary
      alias_component :pagination, Pagination

      def initialize(posts:, page:, total_pages:)
        @posts = posts
        @page = page
        @total_pages = total_pages
      end

      def children
        layout(title: "Posts", current: "/posts")[
          h1["Latest posts"],
          div(class: "post-list")[@posts.map { |post| post_summary(post: post) }],
          pagination(current: @page, total: @total_pages, path: "/posts")
        ]
      end
    end
  end
end
