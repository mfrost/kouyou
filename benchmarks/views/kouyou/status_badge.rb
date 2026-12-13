# frozen_string_literal: true

module Views
  module Kouyou
    # A post's status as a coloured label.
    class StatusBadge
      include ::Kouyou::Component

      def initialize(status:) = @status = status

      def children = span(class: ["badge", "badge-#{@status}"])[@status.capitalize]
    end
  end
end
