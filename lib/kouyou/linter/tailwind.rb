# frozen_string_literal: true

require "kouyou/linter"

module Kouyou
  class Linter
    # Tailwind utilities on one element that set the same property under the
    # same variants, such as `p-2 p-4` or `flex block`. Which one applies
    # depends on the order of the stylesheet, not of the class attribute, so
    # one is always silently ignored. Wiring can produce these: merging
    # `p-4` into a child's `p-2` keeps both.
    #
    # Only exact conflicts are reported. A narrower utility after a broader
    # one (`p-4 px-2`) is how Tailwind refines, and classes outside the
    # groups below (`card`, custom utilities) are skipped. Not a default rule:
    # require "kouyou/linter/tailwind" and add it.
    #
    # @example
    #   Kouyou::Linter.new(rules: [*Kouyou::Linter::DEFAULT_RULES, Kouyou::Linter::TailwindConflicts])
    class TailwindConflicts < Rule
      COLORS = %w[
        red orange amber yellow lime green emerald teal cyan sky blue indigo violet purple fuchsia pink rose
        slate gray zinc neutral stone taupe mauve mist olive
      ].join("|")
      COLOR = "(?:(?:#{COLORS})-\\d{2,3}(?:/[\\w.]+)?|black|white|transparent|current|inherit" \
              "|\\[(?:#|rgb|hsl|oklch|oklab|color:|var\\()[^\\]]*\\])".freeze

      # Any value a spacing or sizing utility takes: a scale step, a keyword,
      # a fraction, an arbitrary value or a CSS variable.
      VALUE = "(?:[\\w./]+|\\[[^\\]]+\\]|\\([^)]+\\))"
      LENGTH = "(?:xs|sm|base|lg|xl|[2-9]xl|\\[(?:length:)?[\\d.]+(?:px|rem|em|%|vw|vh|ch)?\\])"
      SIDES = { "" => "", "x" => "-x", "y" => "-y", "t" => "-top", "r" => "-right", "b" => "-bottom",
                "l" => "-left", "s" => "-start", "e" => "-end" }.freeze
      CORNERS = %w[t r b l s e tl tr br bl ss se es ee].freeze

      # Groups in order, first match wins: keyword lists before the patterns
      # that share their prefix (`text-center` before `text-<color>`).
      GROUPS = [
        ["display", /\A(?:block|inline-block|inline|flex|inline-flex|grid|inline-grid|hidden|contents|flow-root|
                      list-item|table|inline-table|table-row|table-cell)\z/x],
        ["position", /\A(?:static|fixed|absolute|relative|sticky)\z/],
        ["visibility", /\A(?:visible|invisible|collapse)\z/],
        ["float", /\Afloat-(?:left|right|start|end|none)\z/],
        ["flex direction", /\Aflex-(?:row|row-reverse|col|col-reverse)\z/],
        ["flex wrap", /\Aflex-(?:wrap|wrap-reverse|nowrap)\z/],
        ["flex", /\Aflex-(?:1|auto|initial|none|#{VALUE})\z/],
        ["justify-content", /\Ajustify-(?:start|end|center|between|around|evenly|stretch|normal|baseline)\z/],
        ["align-items", /\Aitems-(?:start|end|center|baseline|stretch)\z/],
        ["text-align", /\Atext-(?:left|center|right|justify|start|end)\z/],
        ["text-wrap", /\Atext-(?:wrap|nowrap|balance|pretty)\z/],
        ["text-overflow", /\Atext-(?:ellipsis|clip)\z/],
        ["font-size", %r{\Atext-#{LENGTH}(?:/#{VALUE})?\z}],
        ["color", /\Atext-#{COLOR}\z/],
        ["font-weight", /\Afont-(?:thin|extralight|light|normal|medium|semibold|bold|extrabold|black)\z/],
        ["font-style", /\A(?:italic|not-italic)\z/],
        ["text-transform", /\A(?:uppercase|lowercase|capitalize|normal-case)\z/],
        ["text-decoration-line", /\A(?:underline|overline|line-through|no-underline)\z/],
        ["line-height", /\Aleading-#{VALUE}\z/],
        ["letter-spacing", /\Atracking-#{VALUE}\z/],
        ["background-color", /\Abg-#{COLOR}\z/],
        ["border-style", /\Aborder-(?:solid|dashed|dotted|double|hidden|none)\z/],
        ["border-color", /\Aborder-#{COLOR}\z/],
        *SIDES.map do |side, name|
          prefix = side.empty? ? "border" : "border-#{side}"
          ["border-width#{name}", /\A#{prefix}(?:-(?:\d+|\[[^\]]+\]))?\z/]
        end,
        ["border-radius", /\Arounded(?:-(?!(?:#{CORNERS.join("|")})(?:-|\z))#{VALUE})?\z/],
        *CORNERS.map { |corner| ["border-radius-#{corner}", /\Arounded-#{corner}(?:-#{VALUE})?\z/] },
        ["box-shadow", /\Ashadow(?:-(?:2xs|xs|sm|md|lg|xl|2xl|none))?\z/],
        ["shadow color", /\Ashadow-#{COLOR}\z/],
        ["opacity", /\Aopacity-#{VALUE}\z/],
        ["z-index", /\Az-#{VALUE}\z/],
        ["overflow", /\Aoverflow-(?:auto|hidden|clip|visible|scroll)\z/],
        ["overflow-x", /\Aoverflow-x-(?:auto|hidden|clip|visible|scroll)\z/],
        ["overflow-y", /\Aoverflow-y-(?:auto|hidden|clip|visible|scroll)\z/],
        *SIDES.map { |side, name| ["padding#{name}", /\Ap#{side}-#{VALUE}\z/] },
        *SIDES.map { |side, name| ["margin#{name}", /\Am#{side}-#{VALUE}\z/] },
        ["gap", /\Agap-#{VALUE}\z/], ["column-gap", /\Agap-x-#{VALUE}\z/], ["row-gap", /\Agap-y-#{VALUE}\z/],
        ["width", /\Aw-#{VALUE}\z/], ["height", /\Ah-#{VALUE}\z/], ["size", /\Asize-#{VALUE}\z/],
        ["min-width", /\Amin-w-#{VALUE}\z/], ["max-width", /\Amax-w-#{VALUE}\z/],
        ["min-height", /\Amin-h-#{VALUE}\z/], ["max-height", /\Amax-h-#{VALUE}\z/],
        ["inset", /\Ainset-#{VALUE}\z/], ["inset-x", /\Ainset-x-#{VALUE}\z/], ["inset-y", /\Ainset-y-#{VALUE}\z/],
        ["top", /\Atop-#{VALUE}\z/], ["right", /\Aright-#{VALUE}\z/], ["bottom", /\Abottom-#{VALUE}\z/],
        ["left", /\Aleft-#{VALUE}\z/],
        ["cursor", /\Acursor-[\w-]+\z/], ["pointer-events", /\Apointer-events-(?:auto|none)\z/],
        ["user-select", /\Aselect-(?:none|text|all|auto)\z/]
      ].freeze
      private_constant :COLORS, :COLOR, :VALUE, :LENGTH, :SIDES, :CORNERS, :GROUPS

      # A parsed Tailwind class: variants such as `md:` and `hover:`, then the
      # utility, important with a leading or trailing `!` and negative with a
      # leading `-`.
      Utility = Data.define(:token, :variants, :important, :name) do
        # @param token [String] a class, such as `md:-mt-2!`
        # @return [Utility]
        def self.parse(token)
          *variants, utility = split_variants(token)
          important = utility.start_with?("!") || utility.end_with?("!")
          name = utility.delete_prefix("!").delete_suffix("!").delete_prefix("-")
          new(token:, variants:, important:, name:)
        end

        # Splits on `:` outside brackets, which arbitrary values and variants
        # can contain (`[mask-type:luminance]`, `[&:hover]:p-2`).
        def self.split_variants(token)
          depth = 0
          token.each_char.with_object([+""]) do |char, parts|
            depth += 1 if "[(".include?(char)
            depth -= 1 if "])".include?(char)
            if char == ":" && depth.zero?
              parts << +""
            else
              parts.last << char
            end
          end
        end
        private_class_method :split_variants

        # @return [String, nil] the property it sets, from {GROUPS}; nil if
        #   it isn't in a group
        def group = GROUPS.find { |_group, pattern| pattern.match?(name) }&.first

        # Utilities conflict when they set the same property under the same
        # variants, in order, and importance.
        #
        # @return [Array]
        def conflict_key = [group, variants, important]

        # @return [String] the class as written
        def to_s = token
      end
      private_constant :Utility

      # (see Rule#check)
      def check(element, path)
        utilities = element.attributes.fetch(:class).value.tokens.uniq.map { |token| Utility.parse(token) }
        utilities.group_by(&:conflict_key).filter_map do |(group, *), conflicting|
          next if group.nil? || conflicting.size < 2

          offense(element, path, "#{conflicting.join(" and ")} both set #{group}; which applies depends on the " \
                                 "stylesheet, not the order here")
        end
      end
    end
  end
end
