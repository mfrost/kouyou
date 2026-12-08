# frozen_string_literal: true

module Kouyou
  class Linter
    # An element's ancestors, elements and components, with DOM-style
    # queries such as {#closest}. Nodes don't keep references to their
    # parents, since one node can appear in several places and a component
    # builds new children on each call, so the walk builds paths as it goes.
    #
    # @!attribute [r] ancestors
    #   @return [Array<Node>] the elements and components above, outermost
    #     first
    Path = Data.define(:ancestors) do
      # @return [Element, nil] the nearest element ancestor, skipping
      #   components
      def parent = elements.first

      # @return [Array<Element>] the elements above, nearest first
      def elements = ancestors.reverse.grep(Element)

      # @param tags [Array<String>]
      # @return [Element, nil] the nearest ancestor with one of the tags
      def closest(*tags) = elements.find { |element| tags.include?(element.tag) }

      # @param tags [Array<String>]
      # @return [Boolean]
      def inside?(*tags) = !closest(*tags).nil?

      # @param node [Node]
      # @return [Path] extended with the node
      def with(node) = Path.new(ancestors: [*ancestors, node])

      # @return [String] tags and components' class names, such as
      #   `OrderCard > article > p`
      def to_s = ancestors.map { |node| label(node) }.join(" > ")

      private

      def label(node) = node.is_a?(Element) ? node.tag : (node.class.name || "(component)")
    end
  end
end
