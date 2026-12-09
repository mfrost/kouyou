# frozen_string_literal: true

module Kouyou
  # The tree protocol, as in the DOM: a node has children, a root, and
  # renders to HTML. An {Element}'s children are what it was given. A
  # component is an ordinary object that includes Node and defines
  # `children` to build its part of the tree from its own state; most
  # include {Component}, which adds the HTML vocabulary.
  #
  # The subtree isn't kept. It's built whenever something reads it (once per
  # render), so state changed through the component's own methods shows in
  # the next render, and there is nothing to invalidate.
  #
  # @example
  #   class Greeting
  #     include Kouyou::Node
  #
  #     def initialize(name) = @name = name
  #
  #     def children = Kouyou::HTML::P.new["Hello, ", @name]
  #   end
  #
  #   Greeting.new("Ada").to_html # => "<p>Hello, Ada</p>"
  module Node
    # Define this to build the node's children: an element, text, another
    # node, nil, or an Array of them. The default builds nothing.
    #
    # @return [Object, Array, nil]
    def children = []

    # The single top-level element this node builds, found through nested
    # nodes. Lets a parent reach the element a child component renders as.
    #
    # @return [Element]
    # @raise [Kouyou::BuildError] if the node builds anything but one element
    #   (or one node with a root)
    def root
      node = children
      node = node.first if node.is_a?(Array) && node.size == 1

      case node
      when Element then node
      when Node then node.root
      when Array, nil
        raise BuildError,
              "#{self.class.name} builds #{Array(node).size} top-level nodes, so it has no single root element"
      else raise BuildError, "#{self.class.name} builds a #{node.class} at the top level, so it has no root element"
      end
    end

    # `to_s` stays Ruby's default on purpose: if it rendered, interpolating a
    # node would build it as a side effect, and the HTML would then be
    # escaped as text.
    #
    # @return [String] the node as HTML, by {Renderer::HTML}
    def to_html = Renderer::HTML.new.render(self)

    # @return [String] the text without tags, like the DOM's `textContent`
    def text_content = Renderer::Text.new.render(self)
  end
end
