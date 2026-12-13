# frozen_string_literal: true

module Views
  module ViewComponent
    # Links to each page of a list.
    class Pagination < ::ViewComponent::Base
      def initialize(current:, total:, path:)
        @current = current
        @total = total
        @path = path
      end
    end
  end
end
