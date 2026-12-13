# frozen_string_literal: true

module Views
  module ViewComponent
    # The form for a new comment, shown again with its errors.
    class CommentForm < ::ViewComponent::Base
      def initialize(post:, fields:, body:)
        @post = post
        @fields = fields
        @body = body
      end
    end
  end
end
