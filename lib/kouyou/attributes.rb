# frozen_string_literal: true

module Kouyou
  # An element's attributes: each name and value is parsed into an
  # {Attribute} when they're given, and those left out (`nil`, or `false` on
  # a boolean attribute) are dropped. Frozen; changed by replacement.
  #
  # @example
  #   Kouyou::Attributes.new(class: ["card", "open"], "data-id": 1).to_html
  #   # => ' class="card open" data-id="1"'
  class Attributes
    include Enumerable

    # @param attributes [Hash{String, Symbol => Object}]
    # @raise [Kouyou::ArgumentError] for anything but a Hash, and for an
    #   attribute {Attribute} refuses
    def initialize(attributes)
      raise Kouyou::ArgumentError, "attributes must be a Hash, got #{attributes.inspect}" unless attributes.is_a?(Hash)

      @attributes = {}
      attributes.each do |name, value|
        attribute = Attribute.new(name, value)
        @attributes[attribute.name] = attribute unless attribute.omitted?
      end
      @attributes.freeze
      freeze
    end

    # @param name [String, Symbol]
    # @return [Attribute, nil]
    def [](name) = @attributes[name.to_s]

    # @yieldparam attribute [Attribute] each, in the order given
    # @return [Enumerator] without a block
    def each(&)
      return to_enum(:each) unless block_given?

      @attributes.each_value(&)
      self
    end

    # @return [Boolean] whether there are no attributes to write
    def empty? = @attributes.empty?

    # @return [Hash{String => String, true}] names to their values
    def to_h = @attributes.transform_values(&:value)

    # Attributes are equal when they have the same attributes, in any order,
    # as the DOM's `isEqualNode` compares them. They're frozen, so they're
    # safe as Hash keys.
    #
    # @param other [Object]
    # @return [Boolean]
    def ==(other) = other.is_a?(Attributes) && by_name == other.by_name
    alias eql? ==

    # @return [Integer]
    def hash = [Attributes, @attributes].hash

    # @return [String] such as `#<Kouyou::Attributes id="x" hidden>`
    def inspect = "#<#{self.class.name}#{to_html}>"

    # @return [String] each attribute after a space, such as ` id="x" hidden`
    def to_html = each_with_object(+"") { |attribute, html| html << attribute.to_html }

    protected

    def by_name = @attributes
  end
end
