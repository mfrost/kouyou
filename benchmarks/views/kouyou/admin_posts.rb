# frozen_string_literal: true

module Views
  module Kouyou
    # The admin's list of posts, each with a status and a menu of actions.
    class AdminPosts
      include ::Kouyou::Component

      HEADINGS = %w[Title Author Status Published Comments].freeze

      alias_component :layout, Layout
      alias_component :post_row, PostRow

      def initialize(posts:) = @posts = posts

      def children
        layout(title: "Posts", current: "/admin/posts")[
          header(class: "page-header")[
            h1["Posts"],
            a(href: "/admin/posts/new", class: "btn btn-primary")["New post"]
          ],
          table(class: "table posts")[
            thead[
              tr[
                HEADINGS.map { |heading| th(scope: "col")[heading] },
                th(scope: "col")[span(class: "sr-only")["Actions"]]
              ]
            ],
            tbody[@posts.map { |post| post_row(post: post) }]
          ]
        ]
      end
    end
  end
end
