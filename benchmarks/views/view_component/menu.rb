# frozen_string_literal: true

module Views
  module ViewComponent
    # A disclosure menu of a post's actions.
    class Menu < ::ViewComponent::Base
      def initialize(id:, label:, actions:)
        @id = id
        @label = label
        @actions = actions
      end
    end
  end
end
