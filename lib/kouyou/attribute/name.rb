# frozen_string_literal: true

module Kouyou
  class Attribute
    # An attribute's name. It renders as written and compares ignoring ASCII
    # case, as the DOM does, so `viewBox` equals `viewbox`:
    #
    #   %w[class id title].include?(attribute.name)
    #
    # Predicates cover what the browser does with the value: run it as
    # script, load it as a URL, or split it into tokens.
    #
    # @example
    #   Kouyou::Attribute::Name.new(:TITLE) == "title" # => true
    class Name
      UNSAFE = %r{[<>&"'/=\s\x00]}

      # SVG animation elements write `to`, `from`, `by` and `values` to the
      # attribute their `attributeName` names, which can be `href`. `data` is
      # the URL an <object> loads.
      URLS = %w[href src action formaction lowsrc dynsrc background ping data to from by values].freeze

      # HTML's token lists, ARIA's lists of IDs, and Stimulus's controllers
      # and actions. `for` isn't one: on <label> it's a single ID.
      TOKEN_LISTS = %w[
        class rel sandbox headers accesskey ping itemprop itemref itemtype blocking part
        aria-controls aria-describedby aria-labelledby aria-owns aria-flowto
        data-controller data-action
      ].freeze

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
      private_constant :UNSAFE, :URLS, :TOKEN_LISTS, :TRUE_FALSE, :KEYWORDS

      # @param name [Name, String, Symbol]
      # @return [Name]
      # @raise [Kouyou::ArgumentError] as {#initialize}
      def self.from(name) = name.is_a?(Name) ? name : new(name)

      # @param name [String, Symbol]
      # @raise [Kouyou::ArgumentError] if the name isn't a String or Symbol,
      #   or would break the markup
      def initialize(name)
        @name = parse(name).dup.freeze
        @folded = @name.downcase(:ascii).freeze
        freeze
      end

      # @return [String] the name as written
      def to_s = @name
      alias to_str to_s

      # @param other [Object]
      # @return [Boolean]
      def ==(other)
        case other
        when Name then folded == other.folded
        when String then folded == other.downcase(:ascii)
        else false
        end
      end

      # Equal names are the same Hash key, so {Attributes} keeps `class` and
      # `CLASS` as one attribute.
      #
      # @param other [Object]
      # @return [Boolean]
      def eql?(other) = other.is_a?(Name) && folded == other.folded

      # @return [Integer]
      def hash = [Name, folded].hash

      # @return [Boolean]
      def event_handler? = script_key.start_with?("on") && script_key.length > 2 && !script_key.include?("-")

      # @return [Boolean] whether the browser runs the value as script or
      #   renders it as a document
      def script? = event_handler? || script_key == "srcdoc"

      # Matched ignoring any namespace prefix: in SVG parsed as XML, any
      # prefix can be bound to XLink, so `x:href` is a URL too.
      #
      # @return [Boolean] whether the browser loads or navigates to the value
      def url? = URLS.include?(local)

      # @return [Boolean] whether the value is a `;`-separated list of URLs
      def url_list? = local == "values"

      # @return [Boolean] whether the value is a space-separated list of tokens
      def token_list? = TOKEN_LISTS.include?(folded)

      # @return [Boolean]
      def data? = folded.start_with?("data-")

      # @return [Boolean]
      def aria? = folded.start_with?("aria-")

      # @return [Boolean]
      def namespaced? = @name.include?(":")

      # @return [Array(String, String), nil] the keywords for true and false,
      #   such as `%w[yes no]` for `translate`; nil if it doesn't take a pair
      def true_false_keywords = KEYWORDS[folded] || (TRUE_FALSE if aria?)

      # @return [String]
      def inspect = "#<#{self.class.name} #{@name}>"

      protected

      # The name as the DOM compares it.
      attr_reader :folded

      private

      def parse(name)
        name = case name
               when String then name
               when Symbol then name.name
               else raise Kouyou::ArgumentError, "attribute names must be Strings or Symbols, got #{name.inspect}"
               end
        raise Kouyou::ArgumentError, "unsafe attribute name: #{name.inspect}" if UNSAFE.match?(name)

        name
      end

      def local = folded.sub(/\A.*:/m, "")

      # Matched more strictly than browsers, which only ignore ASCII case:
      # anything but letters and `-` is dropped first, so `on_click` counts.
      def script_key = @name.downcase.delete("^a-z-")
    end
  end
end
