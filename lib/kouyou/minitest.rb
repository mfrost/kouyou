# frozen_string_literal: true

require "minitest"
require "kouyou/linter"

module Kouyou
  # Minitest assertions for Kouyou. Not loaded by `require "kouyou"`: require
  # "kouyou/minitest" in your test helper and include it in your tests.
  #
  # @example
  #   class OrderCardTest < Minitest::Test
  #     include Kouyou::Minitest
  #
  #     def test_markup
  #       assert_no_lint_offenses OrderCard.new(order)
  #     end
  #   end
  module Minitest
    # Fails with each offense the {Linter} finds, one per line.
    #
    # @param node [Node, Object] a tree, as for {Linter#lint}
    # @param rules [Array<Class>] as for {Linter#initialize}
    # @return [true]
    def assert_no_lint_offenses(node, rules: Linter::DEFAULT_RULES)
      offenses = Linter.new(rules:).lint(node)
      assert offenses.empty?, lambda {
        "expected no lint offenses, found #{offenses.size}:\n#{offenses.map { |offense| "  #{offense}" }.join("\n")}"
      }
    end
  end
end
