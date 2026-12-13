# frozen_string_literal: true

module Views
  module ViewComponent
    # The author of a post, with their avatar and bio.
    class AuthorCard < ::ViewComponent::Base
      def initialize(author:) = @author = author
    end
  end
end
