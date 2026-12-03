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
  # exactly the Ruby value. That makes it safe as HTML, but not as script:
  # the browser runs an event handler, a `srcdoc` document or a
  # `javascript:` URL after reading the value back. So event handlers and
  # `srcdoc` raise, and `javascript:` URLs are left out, unless the value is
  # trusted: a {SafeString}, or a String whose `html_safe?` is true.
  #
  # @example
  #   Kouyou::Attribute.new(:draggable, false).to_html # => ' draggable="false"'
  class Attribute
    UNSAFE_NAME = %r{[<>&"'/=\s\x00]}
    # SVG animation elements write `to`, `from`, `by` and `values` to the
    # attribute their `attributeName` names, which can be `href`. `data` is
    # the URL an <object> loads.
    URLS = %w[href src action formaction lowsrc dynsrc background ping data to from by values].freeze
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
    private_constant :UNSAFE_NAME, :URLS, :TRUE_FALSE, :KEYWORDS

    # @return [String]
    attr_reader :name

    # @return [String, true, nil] the text, true for a bare attribute, or nil
    #   when the attribute is left out
    attr_reader :value

    # @param name [String, Symbol]
    # @param value [Object]
    # @raise [Kouyou::ArgumentError] for a name that isn't a String or
    #   Symbol, or that contains characters that would break the markup; for
    #   a Hash value; and for an untrusted value that would run as script
    def initialize(name, value)
      @name = parse_name(name)
      @trusted = trusted_value?(value)
      refuse_untrusted_script(value)
      @value = parse_value(value)
      freeze
    end

    # Equality ignores trust: trusted or not, the attribute renders the same.
    #
    # @return [Boolean] whether the value was trusted: a {SafeString}, or a
    #   String whose `html_safe?` is true
    def trusted? = @trusted

    # Matched more strictly than browsers, which only ignore ASCII case:
    # anything but letters and `-` is dropped first, so `on_click` counts.
    #
    # @return [Boolean] whether the browser runs the value as script or
    #   markup: an event handler (`on*`) or `srcdoc`
    def script?
      key = name.downcase.delete("^a-z-")
      key == "srcdoc" || (key.start_with?("on") && key.length > 2 && !key.include?("-"))
    end

    # Matched ignoring ASCII case and any namespace prefix: in SVG parsed as
    # XML, any prefix can be bound to XLink, so `x:href` is a URL too.
    #
    # @return [Boolean] whether the value is a URL the browser loads or
    #   navigates to
    def url? = URLS.include?(local_name)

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

    def trusted_value?(value)
      value.is_a?(SafeString) || (value.is_a?(String) && value.respond_to?(:html_safe?) && value.html_safe?)
    end

    def refuse_untrusted_script(value)
      return if value.nil? || trusted? || !script?

      raise Kouyou::ArgumentError, "unsafe attribute name: #{name.inspect} runs its value as script, " \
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

    def local_name = name.downcase(:ascii).sub(/\A.*:/m, "")

    # A `values` list is `;`-separated, and any entry can be used.
    def javascript_url_in?(text)
      urls = local_name == "values" ? text.split(";") : [text]
      urls.any? { |url| javascript_url?(url) }
    end

    # As the URL parser reads a scheme: leading control characters and
    # spaces stripped, tabs and newlines removed anywhere, ASCII case ignored.
    def javascript_url?(url)
      url.sub(/\A[\x00-\x20]+/, "").delete("\t\n\r").downcase(:ascii).start_with?("javascript:")
    end

    def keyword(value)
      key = name.downcase(:ascii)
      pair = KEYWORDS[key] || (TRUE_FALSE if key.start_with?("aria-"))
      return value || nil unless pair

      value ? pair.first : pair.last
    end
  end
end
