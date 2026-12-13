# frozen_string_literal: true

module Views
  module Phlex
    # One reader's comment on a post.
    class CommentCard < ::Phlex::HTML
      def initialize(comment:) = @comment = comment

      def view_template
        li(class: "comment", id: "comment-#{@comment.id}") do
          article do
            header do
              span(class: "comment-author") { @comment.author_name }
              time(datetime: @comment.posted_on.iso8601) { @comment.posted_on.strftime("%B %-d, %Y") }
            end
            p { @comment.body }
          end
        end
      end
    end
  end
end
