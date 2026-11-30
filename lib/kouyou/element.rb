# frozen_string_literal: true

module Kouyou
  # An HTML element in the tree. Each tag has its own subclass in
  # {Kouyou::HTML}, which supplies the tag.
  #
  # An element is a {Node} whose children are whatever it was given, and it
  # is its own root.
  #
  # @example
  #   Kouyou::HTML::Div.new(class: "card")[Kouyou::HTML::H1.new["Hi"]]
  class Element
    include Node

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

    # @return [self]
    def root = self
  end

  # An element that can't have children, such as <br> or <input>. Renderers
  # write it without a closing tag.
  class VoidElement < Element
    # @raise [Kouyou::ArgumentError] unless `children` is an empty Array: a
    #   void element has no children
    def children=(children)
      unless children.is_a?(Array) && children.empty?
        raise Kouyou::ArgumentError, "<#{tag}> is a void element and can't have children"
      end

      super
    end
  end
end
