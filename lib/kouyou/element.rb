# frozen_string_literal: true

module Kouyou
  # An HTML element in the tree. Each tag has its own subclass in
  # {Kouyou::HTML}, which supplies the tag.
  #
  # @example
  #   Kouyou::HTML::Div.new(class: "card")[Kouyou::HTML::H1.new["Hi"]]
  class Element
    # @return [Attributes] the attributes written into the opening tag
    attr_reader :attributes

    # @return [Array] the nodes rendered inside the element
    attr_reader :children

    # @param attributes [Hash, Attributes] see {#attributes=}
    # @param children [Array] see {#children=}
    def initialize(attributes = {}, children = [])
      self.attributes = attributes
      self.children = children
    end

    # @param attributes [Hash, Attributes] replaces the attributes; a Hash is
    #   parsed into {Attributes}
    # @raise [Kouyou::ArgumentError] for attributes {Attributes} refuses
    def attributes=(attributes)
      @attributes = attributes.is_a?(Attributes) ? attributes : Attributes.new(attributes)
    end

    # @param children [Array] nodes: elements, text, nil, or arrays of them;
    #   replaces any earlier children
    # @raise [Kouyou::ArgumentError] for anything but an Array
    def children=(children)
      raise Kouyou::ArgumentError, "children must be an Array, got #{children.inspect}" unless children.is_a?(Array)

      @children = children
    end

    # Sets the children and returns the element, so templates nest as one
    # expression.
    #
    # @return [self]
    def [](*children)
      self.children = children
      self
    end
  end
end
