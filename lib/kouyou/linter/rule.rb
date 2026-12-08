# frozen_string_literal: true

module Kouyou
  class Linter
    # Base class for rules. Most rules override {#check} to inspect one
    # element at a time. Rules that compare elements, such as duplicate ids,
    # override {#lint} to inspect the whole document.
    #
    # @example
    #   class NoMarquee < Kouyou::Linter::Rule
    #     def check(element, path)
    #       offense(element, path, "<marquee> is obsolete") if element.tag == "marquee"
    #     end
    #   end
    class Rule
      # @param document [Document]
      # @return [Array<Offense>]
      def lint(document)
        document.flat_map { |element, path| Array(check(element, path)) }
      end

      # Override to inspect each element.
      #
      # @param element [Element]
      # @param path [Path] where it is
      # @return [Offense, Array<Offense>, nil]
      def check(element, path); end

      private

      def offense(element, path, message)
        Offense.new(rule: self.class, element:, path:, message:)
      end
    end
  end
end
