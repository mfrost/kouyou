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

    # Attributes whose values are space-separated lists, which {#merge}
    # combines: HTML's token lists, ARIA's lists of IDs, and Stimulus's
    # controllers and actions. `for` isn't one: on <label> it's a single ID.
    TOKEN_LISTS = %w[
      class rel sandbox headers accesskey ping itemprop itemref itemtype blocking part
      aria-controls aria-describedby aria-labelledby aria-owns aria-flowto
      data-controller data-action
    ].freeze
    private_constant :TOKEN_LISTS

    # @param attributes [Hash, Attributes] an Attributes as it is; a Hash parsed
    # @return [Attributes]
    def self.from(attributes) = attributes.is_a?(Attributes) ? attributes : new(attributes)

    # @param attributes [Hash{String, Symbol => Object}] values are parsed
    #   into {Attribute}s; an Attribute is kept as it is
    # @raise [Kouyou::ArgumentError] for anything but a Hash, and for an
    #   attribute {Attribute} refuses
    def initialize(attributes)
      raise Kouyou::ArgumentError, "attributes must be a Hash, got #{attributes.inspect}" unless attributes.is_a?(Hash)

      @attributes = {}
      attributes.each do |name, value|
        attribute = value.is_a?(Attribute) ? value : Attribute.new(name, value)
        @attributes[attribute.name] = attribute unless attribute.omitted?
      end
      @attributes.freeze
      freeze
    end

    # Adds attributes to these, for a parent wiring a child it was given.
    # Merging the same attributes again changes nothing, which matters
    # because templates run on every render.
    #
    # Where both set a name, token lists (`class`, `rel`, `aria-describedby`,
    # `data-action`, ...) are combined without repeats, and anything else is
    # replaced. A block overrides that, as with Hash#merge: it's given the
    # name, both values and the value Kouyou would choose, and its result is
    # parsed as the attribute's value (`nil` removes it).
    #
    # @param other [Hash, Attributes] in a Hash, `nil` or `false` on a
    #   boolean attribute removes it
    # @yieldparam name [String]
    # @yieldparam old [String, true] this value
    # @yieldparam new [String, true] the other's value
    # @yieldparam kouyou [String, true] the value without a block
    # @yieldreturn [Object] the value to parse
    # @return [Attributes] new attributes; these are unchanged
    #
    # @example
    #   Kouyou::Attributes.new(class: "btn", id: "a").merge(class: "wide", id: "b")
    #   # => #<Kouyou::Attributes class="btn wide" id="b">
    #
    # @example Overriding the choice
    #   attributes.merge(other) { |name, old, new, kouyou| name == "data-action" ? new : kouyou }
    def merge(other, &)
      merged = @attributes.dup
      each_given(other) do |name, attribute|
        next merged.delete(name) if attribute.omitted?

        merged[name] = (old = merged[name]) ? choose(old, attribute, &) : attribute
      end
      Attributes.new(merged)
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

    private

    def each_given(other, &)
      if other.is_a?(Attributes)
        other.each { |attribute| yield attribute.name, attribute }
      else
        raise Kouyou::ArgumentError, "attributes must be a Hash, got #{other.inspect}" unless other.is_a?(Hash)

        other.each do |name, value|
          attribute = Attribute.new(name, value)
          yield attribute.name, attribute
        end
      end
    end

    def choose(old, new)
      kouyou = combined(old, new)
      return kouyou unless block_given?

      chosen = yield old.name, old.value, new.value, kouyou.value
      [kouyou, new, old].find { |attribute| attribute.value.equal?(chosen) } || Attribute.new(old.name, chosen)
    end

    def combined(old, new)
      return new unless token_list?(old.name) && old.value.is_a?(String) && new.value.is_a?(String)

      Attribute.new(old.name, (old.value.split + new.value.split).uniq.join(" "))
    end

    def token_list?(name) = TOKEN_LISTS.include?(name.downcase(:ascii))
  end
end
