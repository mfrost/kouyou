# frozen_string_literal: true

module Views
  module ViewComponent
    # One post as a row of the admin table, with a menu of its actions.
    class PostRow < ::ViewComponent::Base
      with_collection_parameter :post

      def initialize(post:) = @post = post
    end
  end
end
