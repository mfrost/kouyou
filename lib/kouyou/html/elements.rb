# frozen_string_literal: true

module Kouyou
  module HTML
    # The template vocabulary for HTML: one private method per element, named
    # after its tag, each returning a new element of its {Kouyou::HTML} class.
    # Children are given with `[]`, so a template is one expression:
    #
    # @example
    #   div(class: "card")[
    #     h2["Title"],
    #     ul[items.map { |item| li[item] }]
    #   ]
    #
    # The methods are private so a component's public interface stays its
    # own. In a template they hide Kernel's methods of the same name: `p` is
    # the <p> element, and `select` is <select>. A class's own methods win
    # over them, as Ruby's lookup has it: with `attr_reader :title`, `title`
    # is the reader, and `tag(:title)` builds the element.
    module Elements
      DOCTYPE = SafeString.new("<!doctype html>")
      private_constant :DOCTYPE

      TAGS.each do |tag, element_class|
        define_method(tag) { |attributes = {}| element_class.new(attributes) }
      end
      private(*TAGS.keys)

      private

      # Builds the element named `name`, for when the class's own method of
      # that name shadows the element method.
      #
      # @example
      #   tag(:title)["Kouyou"]
      #
      # @param name [Symbol, String] an HTML element's tag
      # @param attributes [Hash]
      # @return [Element]
      # @raise [Kouyou::ArgumentError] for a name that isn't an HTML element
      def tag(name, attributes = {})
        element_class = TAGS.fetch(name.to_s) { raise Kouyou::ArgumentError, "#{name.inspect} isn't an HTML element" }
        element_class.new(attributes)
      end

      # @return [SafeString] the HTML5 doctype
      def doctype = DOCTYPE

      # @param string [#to_s] markup to render without escaping
      # @return [SafeString]
      def safe(string) = SafeString.new(string)
    end
  end
end
