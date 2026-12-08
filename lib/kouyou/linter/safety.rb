# frozen_string_literal: true

module Kouyou
  class Linter
    # An <iframe> sandbox with both `allow-scripts` and `allow-same-origin`:
    # a same-origin frame that runs script can remove its own sandbox.
    class SandboxEscape < Rule
      # (see Rule#check)
      def check(element, path)
        return unless element.tag == "iframe"

        sandbox = element.attributes.fetch(:sandbox).value
        return unless sandbox.token?("allow-scripts") && sandbox.token?("allow-same-origin")

        offense(element, path, "sandbox allows scripts and same-origin, so the frame can remove its own sandbox")
      end
    end

    # Inline script from a trusted value: an event handler, `srcdoc`, or a
    # `javascript:` URL marked safe. Not a default rule: it's for apps whose
    # Content Security Policy forbids inline script, where these would be
    # blocked.
    #
    # @example
    #   Kouyou::Linter.new(rules: [*Kouyou::Linter::DEFAULT_RULES, Kouyou::Linter::TrustedScript])
    class TrustedScript < Rule
      # (see Rule#check)
      def check(element, path)
        element.attributes.filter_map do |attribute|
          next unless attribute.trusted? && (attribute.script? || attribute.javascript?)

          offense(element, path, "#{attribute.name} runs inline script, which a strict Content Security " \
                                 "Policy blocks")
        end
      end
    end

    # The default rules for script and sandboxing.
    SAFETY = [SandboxEscape].freeze
  end
end
