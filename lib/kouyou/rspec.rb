# frozen_string_literal: true

require "rspec/expectations"
require "kouyou/linter"

# RSpec matchers for Kouyou. Not loaded by `require "kouyou"`: require
# "kouyou/rspec" in your spec helper.
#
#   expect(OrderCard.new(order)).to have_no_lint_offenses
#   expect(page).to have_no_lint_offenses(rules: [Kouyou::Linter::DuplicateIds])
#
# Fails with each offense the {Kouyou::Linter} finds, one per line.
RSpec::Matchers.define :have_no_lint_offenses do |rules: Kouyou::Linter::DEFAULT_RULES|
  match do |node|
    @offenses = Kouyou::Linter.new(rules:).lint(node)
    @offenses.empty?
  end

  failure_message do
    "expected no lint offenses, found #{@offenses.size}:\n#{@offenses.map { |offense| "  #{offense}" }.join("\n")}"
  end

  failure_message_when_negated { "expected lint offenses, found none" }
end
