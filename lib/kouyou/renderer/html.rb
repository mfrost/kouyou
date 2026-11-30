# frozen_string_literal: true

require "erb/escape"

module Kouyou
  # Renderers turn a tree into output:
  # `Kouyou::Renderer::HTML.new.render(node)`.
  module Renderer
    # Turns a tree into an HTML string, reading it without changing it.
    # nil renders nothing, so `(span["!"] if new?)` can sit in a list of
    # children; Arrays render their items, so children can come from `map`.
    #
    # Strings are escaped, except a String subclass whose `html_safe?` is
    # true, such as Rails' `ActiveSupport::SafeBuffer`: it was escaped when it
    # was built, and escaping it again would show the entities as text.
    class HTML
      # @param node [Node, String, Symbol, Numeric, SafeString, Array, nil]
      # @return [String] the HTML
      # @raise [Kouyou::ArgumentError] for a node it can't render
      #
      # @example
      #   Kouyou::Renderer::HTML.new.render(Kouyou::HTML::P.new["a < b"]) # => "<p>a &lt; b</p>"
      def render(node)
        @html = +""
        visit(node)
        @html
      end

      private

      def visit(node)
        case node
        when VoidElement then open_tag(node)
        when Element
          open_tag(node)
          node.children.each { |child| visit(child) }
          close_tag(node)
        when String then @html << (html_safe?(node) ? node : ERB::Escape.html_escape(node))
        when Symbol, Numeric then @html << ERB::Escape.html_escape(node)
        when Array then node.each { |child| visit(child) }
        when nil then nil
        when SafeString then @html << node.to_s
        # Last: Node is a module, so matching it walks the ancestors.
        when Node then visit(node.children)
        else raise Kouyou::ArgumentError, "can't render #{node.inspect}"
        end
      end

      def open_tag(element) = @html << "<" << element.tag << element.attributes.to_html << ">"

      def close_tag(element) = @html << "</" << element.tag << ">"

      # Plain Strings skip the method check: they're most of the text.
      def html_safe?(string)
        !string.instance_of?(String) && string.respond_to?(:html_safe?) && string.html_safe?
      end
    end
  end
end
