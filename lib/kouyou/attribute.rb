# frozen_string_literal: true

require "erb/escape"
require_relative "attribute/name"
require_relative "attribute/value"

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
  # exactly the Ruby value. That makes it safe as HTML, but not as script:
  # the browser runs an event handler, a `srcdoc` document or a
  # `javascript:` URL after reading the value back. So event handlers and
  # `srcdoc` raise, and `javascript:` URLs are left out, unless the value is
  # trusted: a {SafeString}, or a String whose `html_safe?` is true.
  #
  # @example
  #   Kouyou::Attribute.new(:draggable, false).to_html # => ' draggable="false"'
  class Attribute
    # @return [Name]
    attr_reader :name

    # @return [Value]
    attr_reader :value

    # @param name [Name, String, Symbol]
    # @param value [Object]
    # @raise [Kouyou::ArgumentError] for a name that isn't a String or
    #   Symbol, or that contains characters that would break the markup; for
    #   a Hash value; and for an untrusted value that would run as script
    def initialize(name, value)
      @name = Name.from(name)
      @trusted = trusted_value?(value)
      refuse_untrusted_script(value)
      @value = Value.from(parse_value(value))
      freeze
    end

    # Equality ignores trust: trusted or not, the attribute renders the same.
    #
    # @return [Boolean] whether the value was trusted: a {SafeString}, or a
    #   String whose `html_safe?` is true
    def trusted? = @trusted

    # (see Name#script?)
    def script? = name.script?

    # (see Name#url?)
    def url? = name.url?

    # @return [Boolean] whether the value is a `javascript:` URL, which is
    #   only kept when trusted
    def javascript? = url? && javascript_url_in?(value.to_s)

    # @return [Boolean] whether the attribute is left out: given nil, or
    #   false as a boolean attribute
    def omitted? = value.omitted?

    # @return [String] such as ` id="x"` or ` hidden`; empty when omitted
    def to_html
      if omitted? then ""
      elsif value.bare? then " #{name}"
      else %( #{name}="#{ERB::Escape.html_escape(value.to_s)}")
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

    def trusted_value?(value)
      value.is_a?(SafeString) || (value.is_a?(String) && value.respond_to?(:html_safe?) && value.html_safe?)
    end

    def refuse_untrusted_script(value)
      return if value.nil? || trusted? || !script?

      raise Kouyou::ArgumentError, "unsafe attribute name: #{name.to_s.inspect} runs its value as script, " \
                                   "so the value must be a Kouyou::SafeString"
    end

    def parse_value(value)
      case value
      when nil then nil
      when true, false then keyword(value)
      when Hash
        raise Kouyou::ArgumentError,
              "#{name} can't take a Hash: write each attribute's name in full, such as \"data-id\""
      else
        text = text(value)
        text unless url? && !trusted? && javascript_url_in?(text)
      end
    end

    def text(value) = value.is_a?(Array) ? value.flatten.select(&:itself).join(" ") : value.to_s

    # A `values` list is `;`-separated, and any entry can be used.
    def javascript_url_in?(text)
      urls = name.url_list? ? text.split(";") : [text]
      urls.any? { |url| javascript_url?(url) }
    end

    # As the URL parser reads a scheme: leading control characters and
    # spaces stripped, tabs and newlines removed anywhere, ASCII case ignored.
    def javascript_url?(url)
      url.sub(/\A[\x00-\x20]+/, "").delete("\t\n\r").downcase(:ascii).start_with?("javascript:")
    end

    def keyword(value)
      pair = name.true_false_keywords
      return value || nil unless pair

      value ? pair.first : pair.last
    end
  end
end
