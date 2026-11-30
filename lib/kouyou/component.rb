# frozen_string_literal: true

module Kouyou
  # What components include: the {Node} protocol and the {HTML::Elements}
  # vocabulary, so `children` can be written as one expression. The class
  # keeps its own superclass and constructor.
  #
  # @example
  #   class Heading
  #     include Kouyou::Component
  #
  #     def initialize(title) = @title = title
  #
  #     def children = hgroup[h1[@title], p["Autumn leaves"]]
  #   end
  module Component
    include Node
    include HTML::Elements
  end
end
