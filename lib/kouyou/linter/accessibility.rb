# frozen_string_literal: true

module Kouyou
  class Linter
    # An <img> without `alt`. Screen readers fall back to the file name.
    # Decorative images take `alt=""`.
    class ImageAlt < Rule
      # (see Rule#check)
      def check(element, path)
        return unless element.tag == "img" && element.attributes.fetch(:alt).omitted?

        offense(element, path, %(<img> needs alt; use alt="" if it's decorative))
      end
    end

    # A button or link with nothing for assistive technology to announce: no
    # text inside, no `alt` on an image inside, and no `aria-label`,
    # `aria-labelledby` or `title`. Trusted markup inside counts as text,
    # since it isn't parsed.
    class AccessibleName < Rule
      LABELS = %w[aria-label aria-labelledby title].freeze
      private_constant :LABELS

      # (see Rule#check)
      def check(element, path)
        return unless named?(element)
        return if LABELS.any? { |name| element.attributes[name] } || announced?(element)

        offense(element, path, "<#{element.tag}> has no text or label for assistive technology")
      end

      private

      def named?(element) = element.tag == "button" || (element.tag == "a" && element.attributes[:href])

      # Named from its content: text, or an image's alt inside it.
      def announced?(element) = !element.text_content.strip.empty? || image_with_alt_in?(element.children)

      def image_with_alt_in?(node)
        case node
        when Array then node.any? { |child| image_with_alt_in?(child) }
        when Element then image_with_alt?(node) || image_with_alt_in?(node.children)
        when Node then image_with_alt_in?(node.children)
        else false
        end
      end

      def image_with_alt?(element)
        element.tag == "img" && !element.attributes.fetch(:alt).value.to_s.strip.empty?
      end
    end

    # A form control with no way to be labelled: not inside a <label>,
    # without `aria-label`, `aria-labelledby` or `title`, and without an `id`
    # for a `<label for>` to point at. One with an `id` is skipped, since its
    # label can be anywhere on the page.
    class FormLabel < Rule
      UNLABELLED_INPUTS = %w[hidden submit reset button image].freeze
      LABELS = %w[aria-label aria-labelledby title id].freeze
      private_constant :UNLABELLED_INPUTS, :LABELS

      # (see Rule#check)
      def check(element, path)
        return unless control?(element)
        return if LABELS.any? { |name| element.attributes[name] } || path.inside?("label")

        offense(element, path, "<#{element.tag}> can't be labelled: wrap it in <label> or give it an id")
      end

      private

      def control?(element)
        case element.tag
        when "select", "textarea" then true
        when "input" then !element.attributes.fetch(:type).value.keyword?(*UNLABELLED_INPUTS)
        else false
        end
      end
    end

    # A <meta http-equiv="refresh">, which reloads or redirects the page
    # without the reader asking: screen readers lose their place, and the
    # back button returns to the redirect.
    class MetaRefresh < Rule
      # (see Rule#check)
      def check(element, path)
        return unless element.tag == "meta" && element.attributes.fetch("http-equiv").value.keyword?("refresh")

        offense(element, path, %(http-equiv="refresh" reloads or redirects the page without the reader asking))
      end
    end

    # The default rules for markup assistive technology can't follow.
    ACCESSIBILITY = [ImageAlt, AccessibleName, FormLabel, MetaRefresh].freeze
  end
end
