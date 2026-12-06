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
      @attributes = Attributes.from(attributes)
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

    # Structural equality, as the DOM's `isEqualNode` has it: the same
    # element class, with equal {Attributes} (in any order) and equal
    # children, nested elements compared the same way and other nodes by
    # identity. Children are compared as the tree they render, with nested
    # Arrays flattened and nil dropped, so `div[[li["a"]], nil]` equals
    # `div[li["a"]]`. A subclass such as `SubmitButton < HTML::Button` isn't
    # equal to a plain HTML::Button.
    #
    # `eql?` and `hash` stay identity-based: elements change (`attributes=`,
    # `children=`), and a structural hash would lose them as Hash keys.
    #
    # @param other [Object]
    # @return [Boolean]
    def ==(other)
      equal?(other) || (other.instance_of?(self.class) && attributes == other.attributes && nodes == other.nodes)
    end

    protected

    def nodes = children.flatten.compact
  end

  # An element that can't have children, such as <br> or <input>. Renderers
  # write it without a closing tag.
  class VoidElement < Element
    # @param children [Array] must be empty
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
