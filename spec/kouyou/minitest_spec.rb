# frozen_string_literal: true

require "kouyou/minitest"

RSpec.describe Kouyou::Minitest do
  subject(:test) do
    Class.new do
      include Minitest::Assertions
      include Kouyou::Minitest

      attr_accessor :assertions

      def initialize = @assertions = 0
    end.new
  end

  let(:tree) { Kouyou::HTML::Div.new[Kouyou::HTML::P.new["Hi"]] }
  let(:rule) do
    Class.new(Kouyou::Linter::Rule) do
      def check(element, path) = (offense(element, path, "no <p>, please") if element.tag == "p")
    end
  end

  describe "#assert_no_lint_offenses" do
    it "passes with the default rules" do
      expect(test.assert_no_lint_offenses(tree)).to be(true)
    end

    it "fails, listing each offense" do
      expect { test.assert_no_lint_offenses(tree, rules: [rule]) }
        .to raise_error(Minitest::Assertion, "expected no lint offenses, found 1:\n  div > p: no <p>, please")
    end
  end
end
