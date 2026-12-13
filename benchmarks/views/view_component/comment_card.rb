# frozen_string_literal: true

module Views
  module ViewComponent
    # One reader's comment on a post.
    class CommentCard < ::ViewComponent::Base
      with_collection_parameter :comment

      def initialize(comment:) = @comment = comment
    end
  end
end
