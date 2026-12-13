# frozen_string_literal: true

module Views
  module ViewComponent
    # The admin's list of posts, each with a status and a menu of actions.
    class AdminPosts < ::ViewComponent::Base
      HEADINGS = %w[Title Author Status Published Comments].freeze

      def initialize(posts:) = @posts = posts
    end
  end
end
