# frozen_string_literal: true

module Kouyou
  class Linter
    # Every element in a tree, in document order, with its path, and the ids
    # in the tree. The tree is walked once up front because components build
    # new children on each call, so walking once per rule would build them
    # once per rule.
    class Document
      include Enumerable

      # @param node [Node, Object] a tree, as for {Renderer::HTML#render}
      def initialize(node)
        @elements = []
        @ids = {}
        @duplicate_ids = []
        walk(node, Path.new(ancestors: []))
        [@elements, @ids, @duplicate_ids].each(&:freeze)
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

      # @param id [String]
      # @return [Boolean]
      def id?(id) = @ids.key?(id)

      # Each element whose id is already used earlier in the tree. Labels,
      # ARIA references and fragment links only resolve to the first.
      #
      # @yieldparam id [String]
      # @yieldparam element [Element]
      # @yieldparam path [Path] where it is
      # @yieldparam first [Path] the path to the first element with the id,
      #   ending at that element
      # @return [Enumerator] without a block
      def each_duplicate_id(&)
        return to_enum(:each_duplicate_id) unless block_given?

        @duplicate_ids.each(&)
        self
      end

      private

      def walk(node, path)
        case node
        when Element
          @elements << [node, path]
          index(node, path)
          walk(node.children, path.with(node))
        when Array then node.each { |child| walk(child, path) }
        when Node then walk(node.children, path.with(node))
        end
      end

      def index(element, path)
        id = element.attributes.fetch(:id).value.to_s
        return if id.empty?

        if (first = @ids[id])
          @duplicate_ids << [id, element, path, first]
        else
          @ids[id] = path.with(element)
        end
      end
    end
  end
end
