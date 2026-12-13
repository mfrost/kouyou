# frozen_string_literal: true

module Views
  module Kouyou
    # The form for a new comment, shown again with its errors.
    class CommentForm
      include ::Kouyou::Component

      alias_component :form_field, FormField

      def initialize(post:, fields:, body:)
        @post = post
        @fields = fields
        @body = body
      end

      def children
        form(action: "/posts/#{@post.slug}/comments", method: "post", class: "comment-form", id: "new-comment")[
          h3["Leave a comment"],
          input(type: "hidden", name: "authenticity_token", value: "token-123"),
          @fields.map { |field| form_field(field: field) },
          div(class: "field")[
            label(for: "comment_body")["Comment"],
            textarea(id: "comment_body", name: "comment[body]", rows: 6, required: true)[@body]
          ],
          button(type: "submit", class: "btn btn-primary")["Post comment"]
        ]
      end
    end
  end
end
