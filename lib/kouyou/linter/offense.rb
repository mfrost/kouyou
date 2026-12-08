# frozen_string_literal: true

module Kouyou
  class Linter
    # A problem a {Rule} found.
    #
    # @!attribute [r] rule
    #   @return [Class] the {Rule} that found it
    # @!attribute [r] element
    #   @return [Element]
    # @!attribute [r] path
    #   @return [Path] where the element is
    # @!attribute [r] message
    #   @return [String]
    Offense = Data.define(:rule, :element, :path, :message) do
      # @return [String] such as
      #   `OrderCard > article > p > div: <div> can't be inside <p>; the browser closes the <p> first`
      def to_s = "#{path.with(element)}: #{message}"
    end
  end
end
