# frozen_string_literal: true

module Views
  module Phlex
    # One post as a row of the admin table, with a menu of its actions.
    class PostRow < ::Phlex::HTML
      def initialize(post:) = @post = post

      def view_template
        tr(id: "post-#{@post.id}", class: ["post-row", ("is-draft" if @post.status == "draft")]) do
          td { a(href: "/admin/posts/#{@post.id}/edit") { @post.title } }
          td { @post.author.name }
          td { render StatusBadge.new(status: @post.status) }
          td { time(datetime: @post.published_on.iso8601) { @post.published_on.iso8601 } }
          td(class: "numeric") { @post.comments.size.to_s }
          td(class: "actions") do
            render Menu.new(
              id: "post-#{@post.id}-actions",
              label: "Actions",
              trigger: { type: "button", class: "btn btn-small", "data-action": "analytics#track" },
              items: @post.actions.map { |action| [action.title, action.path] }
            )
          end
        end
      end
    end
  end
end
