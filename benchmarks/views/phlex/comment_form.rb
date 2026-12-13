# frozen_string_literal: true

module Views
  module Phlex
    # The form for a new comment, shown again with its errors.
    class CommentForm < ::Phlex::HTML
      def initialize(post:, fields:, body:)
        @post = post
        @fields = fields
        @body = body
      end

      def view_template
        form(action: "/posts/#{@post.slug}/comments", method: "post", class: "comment-form", id: "new-comment") do
          h3 { "Leave a comment" }
          input(type: "hidden", name: "authenticity_token", value: "token-123")
          @fields.each { |field| render FormField.new(field: field) }
          div(class: "field") do
            label(for: "comment_body") { "Comment" }
            textarea(id: "comment_body", name: "comment[body]", rows: 6, required: true) { @body }
          end
          button(type: "submit", class: "btn btn-primary") { "Post comment" }
        end
      end
    end
  end
end
