# frozen_string_literal: true

module Views
  module Phlex
    # The blog's front page: the latest posts and links to older pages.
    class PostsIndex < ::Phlex::HTML
      def initialize(posts:, page:, total_pages:)
        @posts = posts
        @page = page
        @total_pages = total_pages
      end

      def view_template
        render Layout.new(title: "Posts", current: "/posts") do
          h1 { "Latest posts" }
          div(class: "post-list") { @posts.each { |post| render PostSummary.new(post: post) } }
          render Pagination.new(current: @page, total: @total_pages, path: "/posts")
        end
      end
    end
  end
end
