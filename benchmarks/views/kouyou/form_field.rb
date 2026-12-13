# frozen_string_literal: true

module Views
  module Kouyou
    # One labelled input, with its hint and error.
    class FormField
      include ::Kouyou::Component

      def initialize(field:) = @field = field

      def children
        div(class: ["field", ("field-error" if @field.error)])[
          label(for: id)[@field.label],
          input(
            type: @field.type, id: id, name: "comment[#{@field.name}]", value: @field.value,
            required: @field.required, "aria-invalid": ("true" if @field.error), "aria-describedby": described_by
          ),
          (p(id: "#{id}_hint", class: "hint")[@field.hint] if @field.hint),
          (p(id: "#{id}_error", class: "error")[@field.error] if @field.error)
        ]
      end

      private

      def id = "comment_#{@field.name}"

      def described_by
        ids = [("#{id}_hint" if @field.hint), ("#{id}_error" if @field.error)].compact
        ids unless ids.empty?
      end
    end
  end
end
