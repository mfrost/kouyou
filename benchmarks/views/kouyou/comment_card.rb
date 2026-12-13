# frozen_string_literal: true

module Views
  module Kouyou
    # One reader's comment on a post.
    class CommentCard
      include ::Kouyou::Component

      def initialize(comment:) = @comment = comment

      def children
        li(class: "comment", id: "comment-#{@comment.id}")[
          article[
            header[
              span(class: "comment-author")[@comment.author_name],
              time(datetime: @comment.posted_on.iso8601)[@comment.posted_on.strftime("%B %-d, %Y")]
            ],
            p[@comment.body]
          ]
        ]
      end
    end
  end
end
