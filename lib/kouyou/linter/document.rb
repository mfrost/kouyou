# frozen_string_literal: true

module Kouyou
  class Linter
    # Every element in a tree, in document order, with its path. The tree is
    # walked once up front because components build new children on each
    # call, so walking once per rule would build them once per rule.
    class Document
      include Enumerable

      # @param node [Node, Object] a tree, as for {Renderer::HTML#render}
      def initialize(node)
        @elements = []
        walk(node, Path.new(ancestors: []))
        @elements.freeze
        freeze
      end

      # @yieldparam element [Element]
      # @yieldparam path [Path] where it is
      # @return [Enumerator] without a block
      def each(&)
        return to_enum(:each) unless block_given?

        @elements.each(&)
        self
      end

      private

      def walk(node, path)
        case node
        when Element
          @elements << [node, path]
          walk(node.children, path.with(node))
        when Array then node.each { |child| walk(child, path) }
        when Node then walk(node.children, path.with(node))
        end
      end
    end
  end
end
