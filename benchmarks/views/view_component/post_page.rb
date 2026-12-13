# frozen_string_literal: true

module Views
  module ViewComponent
    # A post in full: the article, its author, comments and the comment form.
    class PostPage < ::ViewComponent::Base
      def initialize(post:, fields:, comment_body:)
        @post = post
        @fields = fields
        @comment_body = comment_body
      end
    end
  end
end
