# frozen_string_literal: true

require "kouyou"
require_relative "linter/path"
require_relative "linter/document"
require_relative "linter/offense"
require_relative "linter/rule"
require_relative "linter/structure"
require_relative "linter/attributes"
require_relative "linter/safety"
require_relative "linter/references"
require_relative "linter/accessibility"

module Kouyou
  # Reports problems in a tree that rendering wouldn't: HTML the browser
  # would rewrite, attributes that don't belong, unsafe or inaccessible
  # markup. It walks the tree as {Renderer::HTML} does, building components'
  # children, and never raises for what it finds.
  #
  # Not loaded by `require "kouyou"`: require "kouyou/linter".
  #
  # @example
  #   Kouyou::Linter.new.lint(page).each { |offense| puts offense }
  #   # OrderCard > article > p > div: <div> can't be inside <p>; the browser closes the <p> first
  class Linter
    # The rules {#initialize} uses by default.
    DEFAULT_RULES = [*STRUCTURE, *ATTRIBUTES, *SAFETY, *IDS, *ACCESSIBILITY].freeze

    # @param rules [Array<Class>] {Rule} subclasses
    def initialize(rules: DEFAULT_RULES)
      @rules = rules.map(&:new)
    end

    # @param node [Node, Object] a tree, as for {Renderer::HTML#render}
    # @return [Array<Offense>] rule by rule, each in document order
    def lint(node)
      document = Document.new(node)
      @rules.flat_map { |rule| rule.lint(document) }
    end
  end
end
