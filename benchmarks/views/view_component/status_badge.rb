# frozen_string_literal: true

module Views
  module ViewComponent
    # A post's status as a coloured label.
    class StatusBadge < ::ViewComponent::Base
      def initialize(status:) = @status = status
    end
  end
end
