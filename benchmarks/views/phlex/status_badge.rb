# frozen_string_literal: true

module Views
  module Phlex
    # A post's status as a coloured label.
    class StatusBadge < ::Phlex::HTML
      def initialize(status:) = @status = status

      def view_template = span(class: ["badge", "badge-#{@status}"]) { @status.capitalize }
    end
  end
end
