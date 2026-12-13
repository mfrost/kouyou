# frozen_string_literal: true

module Views
  module ViewComponent
    # A post's tags as links.
    class TagList < ::ViewComponent::Base
      def initialize(tags:) = @tags = tags
    end
  end
end
