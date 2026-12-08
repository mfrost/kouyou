# frozen_string_literal: true

module Kouyou
  class Linter
    # Elements that can't be inside <p>: the parser closes an open <p> when
    # one starts, so the rest of the paragraph ends up after it. Elements
    # such as <button> and <table> start a new scope, so a <p> outside them
    # doesn't count.
    class ParagraphContent < Rule
      CLOSES_P = %w[
        address article aside blockquote dd details dialog div dl dt fieldset figcaption figure footer form
        h1 h2 h3 h4 h5 h6 header hgroup hr li main menu nav ol p pre search section summary table ul
      ].freeze
      SCOPES = %w[button caption object table td template th].freeze
      private_constant :CLOSES_P, :SCOPES

      # (see Rule#check)
      def check(element, path)
        return unless CLOSES_P.include?(element.tag) && in_paragraph?(path)

        offense(element, path, "<#{element.tag}> can't be inside <p>; the browser closes the <p> first")
      end

      private

      def in_paragraph?(path)
        path.elements.take_while { |ancestor| !SCOPES.include?(ancestor.tag) }.any? { |ancestor| ancestor.tag == "p" }
      end
    end

    # What HTML forbids inside <a> or <button>: interactive content, and
    # anything with a tabindex. A nested <a> or <button> is closed by the
    # parser, and the rest confuse clicks and assistive technology.
    #
    # Interactive as the HTML spec defines it: an <a> only with href, an <input>
    # unless hidden, <audio> and <video> only with controls, and an <img>
    # with usemap or controls.
    class NestedInteractive < Rule
      INTERACTIVE = %w[button details embed iframe label select textarea].freeze
      CONTAINERS = %w[a button].freeze
      private_constant :INTERACTIVE, :CONTAINERS

      # (see Rule#check)
      def check(element, path)
        return unless (container = path.closest(*CONTAINERS))

        if interactive?(element) || nested_link?(element, path)
          offense(element, path, "<#{element.tag}> can't be inside <#{container.tag}>")
        elsif attribute?(element, :tabindex)
          offense(element, path, "<#{element.tag}> with tabindex can't be inside <#{container.tag}>")
        end
      end

      private

      def interactive?(element)
        case element.tag
        when "a" then attribute?(element, :href)
        when "input" then !element.attributes.fetch(:type).value.keyword?("hidden")
        when "img" then attribute?(element, :usemap) || attribute?(element, :controls)
        when "audio", "video" then attribute?(element, :controls)
        else INTERACTIVE.include?(element.tag)
        end
      end

      # The parser closes an open <a> when another starts, href or not.
      def nested_link?(element, path) = element.tag == "a" && path.inside?("a")

      def attribute?(element, name) = !element.attributes.fetch(name).omitted?
    end

    # A <form> inside another: the parser ignores the inner one's tags.
    class NestedForm < Rule
      # (see Rule#check)
      def check(element, path)
        return unless element.tag == "form" && path.inside?("form")

        offense(element, path, "<form> can't be inside <form>; the browser ignores the inner one")
      end
    end

    # An <li> outside a list. An <li> with no parent element is skipped,
    # since a component may render items for a list outside it.
    class ListItemParent < Rule
      LISTS = %w[ul ol menu].freeze
      private_constant :LISTS

      # (see Rule#check)
      def check(element, path)
        return unless element.tag == "li" && (parent = path.parent)
        return if LISTS.include?(parent.tag)

        offense(element, path, "<li> must be inside <ul>, <ol> or <menu>, not <#{parent.tag}>")
      end
    end

    # Table parts outside the element the parser expects them in. Parts with
    # no parent element are skipped, as for {ListItemParent}.
    class TableParts < Rule
      PARENTS = {
        "tr" => %w[table thead tbody tfoot],
        "td" => %w[tr], "th" => %w[tr],
        "thead" => %w[table], "tbody" => %w[table], "tfoot" => %w[table],
        "caption" => %w[table], "colgroup" => %w[table], "col" => %w[colgroup table]
      }.freeze
      private_constant :PARENTS

      # (see Rule#check)
      def check(element, path)
        return unless (parents = PARENTS[element.tag]) && (parent = path.parent)
        return if parents.include?(parent.tag)

        names = parents.map { |tag| "<#{tag}>" }
        offense(element, path, "<#{element.tag}> must be inside #{names.join(" or ")}, not <#{parent.tag}>")
      end
    end

    # The rules for nesting the HTML parser rewrites.
    STRUCTURE = [ParagraphContent, NestedInteractive, NestedForm, ListItemParent, TableParts].freeze
  end
end
