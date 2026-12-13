# frozen_string_literal: true

module Views
  module Kouyou
    # One post as a row of the admin table, with a menu of its actions.
    class PostRow
      include ::Kouyou::Component

      alias_component :status_badge, StatusBadge
      alias_component :dropdown, Menu

      def initialize(post:) = @post = post

      def children
        tr(id: "post-#{@post.id}", class: ["post-row", ("is-draft" if @post.status == "draft")])[
          td[a(href: "/admin/posts/#{@post.id}/edit")[@post.title]],
          td[@post.author.name],
          td[status_badge(status: @post.status)],
          td[time(datetime: @post.published_on.iso8601)[@post.published_on.iso8601]],
          td(class: "numeric")[@post.comments.size.to_s],
          td(class: "actions")[
            dropdown(
              id: "post-#{@post.id}-actions",
              trigger: button(type: "button", class: "btn btn-small", "data-action": "analytics#track")["Actions"],
              items: @post.actions.map { |action| a(href: action.path)[action.title] }
            )
          ]
        ]
      end
    end
  end
end
