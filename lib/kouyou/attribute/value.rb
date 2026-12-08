# frozen_string_literal: true

module Kouyou
  class Attribute
    # An attribute's value, where a bare attribute's value is empty text.
    # Whether to read it as a keyword or a token list depends on the
    # attribute and its element (`type` is a keyword on <input>, but
    # case-sensitive on <ol>), so the caller chooses.
    #
    # @example
    #   value = Kouyou::Attribute.new(:type, "Hidden").value
    #   value.keyword?("hidden") # => true
    class Value
      # HTML splits tokens on ASCII whitespace.
      WHITESPACE = /[\t\n\f\r ]+/
      private_constant :WHITESPACE

      # @param value [String, true, nil] text, true for a bare attribute, or
      #   nil for one that's left out
      # @return [Value]
      def self.from(value)
        case value
        when nil then OMITTED
        when true then BARE
        else new(value)
        end
      end

      # @param text [String, nil] nil for an attribute that's left out
      # @param bare [Boolean] whether it's written as a bare attribute
      def initialize(text, bare: false)
        @text = text&.dup&.freeze
        @bare = bare
        freeze
      end

      # @return [String] the text; empty when bare or omitted
      def to_s = @text.to_s
      alias to_str to_s

      # @return [Boolean] whether it's written without a value, such as
      #   `hidden`
      def bare? = @bare

      # @return [Boolean]
      def omitted? = @text.nil?

      # Ignores ASCII case, as HTML does for enumerated attributes. A bare
      # attribute matches `""`; an omitted one matches nothing.
      #
      # @param keywords [Array<String>]
      # @return [Boolean]
      #
      # @example
      #   attributes.fetch(:type).value.keyword?("hidden")
      def keyword?(*keywords)
        return false if omitted?

        folded = to_s.downcase(:ascii)
        keywords.any? { |keyword| keyword.downcase(:ascii) == folded }
      end

      # @return [Array<String>] split on ASCII whitespace
      def tokens = to_s.split(WHITESPACE).reject(&:empty?)

      # Ignores ASCII case, as HTML does for token lists of keywords such as
      # `sandbox`.
      #
      # @param keyword [String]
      # @return [Boolean]
      #
      # @example
      #   attributes.fetch(:sandbox).value.token?("allow-scripts")
      def token?(keyword)
        folded = keyword.downcase(:ascii)
        tokens.any? { |token| token.downcase(:ascii) == folded }
      end

      # A bare value equals `""`, as it does in the DOM.
      #
      # @param other [Object] a Value or a String
      # @return [Boolean]
      def ==(other)
        case other
        when Value then omitted? == other.omitted? && to_s == other.to_s
        when String then !omitted? && to_s == other
        else false
        end
      end

      # @param other [Object]
      # @return [Boolean]
      def eql?(other) = other.is_a?(Value) && self == other

      # @return [Integer]
      def hash = [Value, @text.nil?, to_s].hash

      # @return [String]
      def inspect
        shown = if omitted? then "omitted"
                elsif bare? then "bare"
                else to_s.inspect
                end
        "#<#{self.class.name} #{shown}>"
      end

      # A bare attribute's value, such as `hidden`'s.
      BARE = new("", bare: true)

      # The value of an attribute that's left out.
      OMITTED = new(nil)
    end
  end
end
