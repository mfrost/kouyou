# frozen_string_literal: true

module Views
  module ViewComponent
    # The blog's front page: the latest posts and links to older pages.
    class PostsIndex < ::ViewComponent::Base
      def initialize(posts:, page:, total_pages:)
        @posts = posts
        @page = page
        @total_pages = total_pages
      end
    end
  end
end
