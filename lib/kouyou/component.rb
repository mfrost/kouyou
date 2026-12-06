# frozen_string_literal: true

module Kouyou
  # What components include: the {Node} protocol and the {HTML::Elements}
  # vocabulary, so `children` can be written as one expression. The class
  # keeps its own superclass and constructor.
  #
  # A component can be given content with `[]`, as an element is given
  # children, and places it among its children with `content`. One that
  # defines no children of its own renders its content.
  #
  # @example
  #   class Card
  #     include Kouyou::Component
  #
  #     def initialize(title) = @title = title
  #
  #     def children = article[h2[@title], content]
  #   end
  #
  #   Card.new("Kouyou")[Kouyou::HTML::P.new["Autumn leaves"]].to_html
  #   # => "<article><h2>Kouyou</h2><p>Autumn leaves</p></article>"
  module Component
    include Node
    include HTML::Elements

    # Gives the class {ComponentAliases#alias_component}.
    #
    # @param base [Module] the class or module including Component
    def self.included(base)
      super
      base.extend(ComponentAliases)
    end

    # @return [Object, Array, nil] the component's content, unless it
    #   defines its own children
    def children = content

    # Gives the component content, which its children place with `content`.
    # It can be given at any time; the next render uses it.
    #
    # @param content [Array] nodes; replaces any earlier content
    # @return [self]
    def [](*content)
      # Named so it can't collide with the class's own instance variables.
      @__content__ = content
      self
    end

    private

    # What the caller gave with `[]`, for `children` to place. The module
    # has no constructor to set it in, so this is where the default lives.
    #
    # @return [Array]
    def content = @__content__ || []
  end
end
