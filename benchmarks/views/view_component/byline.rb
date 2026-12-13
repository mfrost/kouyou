# frozen_string_literal: true

module Views
  module ViewComponent
    # Who wrote a post, and when.
    class Byline < ::ViewComponent::Base
      def initialize(author:, published_on:)
        @author = author
        @published_on = published_on
      end
    end
  end
end
