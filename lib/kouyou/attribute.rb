# frozen_string_literal: true

require "erb/escape"

module Kouyou
  # One attribute, parsed from a name and a value when it's given, so a
  # mistake raises in the template that made it:
  #
  # - The name is a String or Symbol, written as given: `"aria-label"`.
  # - `true` and `false` become the attribute's own keywords where it has a
  #   pair: `draggable: false` is `draggable="false"`, `translate: true` is
  #   `translate="yes"`, and every `aria-*` takes "true" and "false". Other
  #   attributes are boolean, as in HTML: `true` is a bare attribute and
  #   `false` leaves it out. `nil` always leaves it out.
  # - Arrays are token lists, joined with spaces; other values become text.
  #
  # The value is escaped like text when written, so the browser reads back
  # exactly the Ruby value.
  #
  # @example
  #   Kouyou::Attribute.new(:draggable, false).to_html # => ' draggable="false"'
  class Attribute
    UNSAFE_NAME = %r{[<>&"'/=\s\x00]}
    # Enumerated attributes whose keywords are a true/false pair. Leaving
    # one out doesn't mean false: a missing draggable is "auto", a missing
    # spellcheck inherits.
    TRUE_FALSE = %w[true false].freeze
    KEYWORDS = {
      "contenteditable" => TRUE_FALSE,
      "draggable" => TRUE_FALSE,
      "spellcheck" => TRUE_FALSE,
      "writingsuggestions" => TRUE_FALSE,
      "translate" => %w[yes no].freeze,
      "autocorrect" => %w[on off].freeze,
      "autocomplete" => %w[on off].freeze
    }.freeze
    private_constant :UNSAFE_NAME, :TRUE_FALSE, :KEYWORDS

    # @return [String]
    attr_reader :name

    # @return [String, true, nil] the text, true for a bare attribute, or nil
    #   when the attribute is left out
    attr_reader :value

    # @param name [String, Symbol]
    # @param value [Object]
    # @raise [Kouyou::ArgumentError] for a name that isn't a String or
    #   Symbol, or that contains characters that would break the markup, and
    #   for a Hash value
    def initialize(name, value)
      @name = parse_name(name)
      @value = parse_value(value)
      freeze
    end

    # @return [Boolean] whether the attribute is left out: given nil, or
    #   false as a boolean attribute
    def omitted? = value.nil?

    # @return [String] such as ` id="x"` or ` hidden`; empty when omitted
    def to_html
      case value
      when nil then ""
      when true then " #{name}"
      else %( #{name}="#{ERB::Escape.html_escape(value)}")
      end
    end

    # Attributes are equal when they have the same name and value.
    #
    # @param other [Object]
    # @return [Boolean]
    def ==(other) = other.is_a?(Attribute) && name == other.name && value == other.value
    alias eql? ==

    # @return [Integer]
    def hash = [Attribute, name, value].hash

    # @return [String] such as `#<Kouyou::Attribute draggable="false">`
    def inspect = "#<#{self.class.name}#{to_html}>"

    private

    def parse_name(name)
      name = case name
             when String then name
             when Symbol then name.name
             else raise Kouyou::ArgumentError, "attribute names must be Strings or Symbols, got #{name.inspect}"
             end
      raise Kouyou::ArgumentError, "unsafe attribute name: #{name.inspect}" if UNSAFE_NAME.match?(name)

      name
    end

    def parse_value(value)
      case value
      when nil then nil
      when true, false then keyword(value)
      when Hash
        raise Kouyou::ArgumentError,
              "#{name} can't take a Hash: write each attribute's name in full, such as \"data-id\""
      when Array then value.flatten.select(&:itself).join(" ")
      else value.to_s
      end
    end

    def keyword(value)
      key = name.downcase(:ascii)
      pair = KEYWORDS[key] || (TRUE_FALSE if key.start_with?("aria-"))
      return value || nil unless pair

      value ? pair.first : pair.last
    end
  end
end
