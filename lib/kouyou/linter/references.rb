# frozen_string_literal: true

module Kouyou
  class Linter
    # An `id` used twice. Labels, ARIA references and fragment links only
    # resolve to the first.
    class DuplicateIds < Rule
      # (see Rule#lint)
      def lint(document)
        document.each_duplicate_id.map do |id, element, path, first|
          offense(element, path, %(id="#{id}" is already used by #{first}))
        end
      end
    end

    # A reference to an `id` that isn't in the tree: `aria-labelledby`,
    # `<label for>`, `headers`, `list` and the like. Not a default rule: a
    # component linted alone may reference ids elsewhere on its page. Use it
    # for whole pages.
    #
    # @example
    #   Kouyou::Linter.new(rules: [*Kouyou::Linter::DEFAULT_RULES, Kouyou::Linter::MissingReferences])
    class MissingReferences < Rule
      REFERENCES = %w[
        aria-activedescendant aria-controls aria-describedby aria-details aria-errormessage aria-flowto
        aria-labelledby aria-owns commandfor for form headers list popovertarget
      ].freeze
      private_constant :REFERENCES

      # (see Rule#lint)
      def lint(document)
        document.flat_map do |element, path|
          references(element).flat_map do |attribute|
            attribute.value.tokens.reject { |id| document.id?(id) }.map do |id|
              offense(element, path, %(#{attribute.name} refers to id="#{id}", which isn't in the tree))
            end
          end
        end
      end

      private

      def references(element) = element.attributes.select { |attribute| REFERENCES.include?(attribute.name) }
    end

    # The default rules for ids.
    IDS = [DuplicateIds].freeze
  end
end
