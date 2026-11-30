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
    # the <p> element, and `select` is <select>.
    module Elements
      DOCTYPE = SafeString.new("<!doctype html>")
      private_constant :DOCTYPE

      TAGS.each do |tag, element_class|
        define_method(tag) { |attributes = {}| element_class.new(attributes) }
      end
      private(*TAGS.keys)

      private

      # @return [SafeString] the HTML5 doctype
      def doctype = DOCTYPE

      # @param string [#to_s] markup to render without escaping
      # @return [SafeString]
      def safe(string) = SafeString.new(string)
    end
  end
end
