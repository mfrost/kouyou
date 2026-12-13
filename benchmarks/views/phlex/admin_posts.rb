# frozen_string_literal: true

module Views
  module Phlex
    # The admin's list of posts, each with a status and a menu of actions.
    class AdminPosts < ::Phlex::HTML
      HEADINGS = %w[Title Author Status Published Comments].freeze

      def initialize(posts:) = @posts = posts

      def view_template
        render Layout.new(title: "Posts", current: "/admin/posts") do
          header(class: "page-header") do
            h1 { "Posts" }
            a(href: "/admin/posts/new", class: "btn btn-primary") { "New post" }
          end
          table(class: "table posts") do
            thead do
              tr do
                HEADINGS.each { |heading| th(scope: "col") { heading } }
                th(scope: "col") { span(class: "sr-only") { "Actions" } }
              end
            end
            tbody { @posts.each { |post| render PostRow.new(post: post) } }
          end
        end
      end
    end
  end
end
