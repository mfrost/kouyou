# frozen_string_literal: true

module Views
  module ViewComponent
    # One labelled input, with its hint and error.
    class FormField < ::ViewComponent::Base
      with_collection_parameter :field

      def initialize(field:) = @field = field

      def id = "comment_#{@field.name}"

      def described_by
        ids = [("#{id}_hint" if @field.hint), ("#{id}_error" if @field.error)].compact
        ids.join(" ") unless ids.empty?
      end
    end
  end
end
