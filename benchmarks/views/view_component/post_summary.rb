# frozen_string_literal: true

module Views
  module ViewComponent
    # A post in a list: title, byline, excerpt and tags.
    class PostSummary < ::ViewComponent::Base
      with_collection_parameter :post

      def initialize(post:) = @post = post

      def path = "/posts/#{@post.slug}"
    end
  end
end
