# frozen_string_literal: true

module Kouyou
  module Renderer
    # Renders a tree as text, like the DOM's `textContent`: the text of every
    # descendant, in order, without tags. Text isn't escaped, since it's for
    # reading, not markup.
    #
    # Trusted markup (a {SafeString}, or a String whose `html_safe?` is true)
    # isn't parsed, so its tags are included as written.
    class Text
      # @param node [Node, String, Symbol, Numeric, SafeString, Array, nil]
      # @return [String]
      # @raise [Kouyou::ArgumentError] for an unsupported node
      #
      # @example
      #   Kouyou::Renderer::Text.new.render(Kouyou::HTML::P.new["a < ", Kouyou::HTML::Em.new["b"]]) # => "a < b"
      def render(node)
        @text = +""
        visit(node)
        @text
      end

      private

      def visit(node)
        case node
        when String, Symbol, Numeric, SafeString then @text << node.to_s
        when Array then node.each { |child| visit(child) }
        when nil then nil
        # Elements are nodes too: their text is their children's.
        when Node then visit(node.children)
        else raise Kouyou::ArgumentError, "can't render #{node.inspect}"
        end
      end
    end
  end
end
