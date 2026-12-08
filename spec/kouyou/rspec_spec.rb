# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "have_no_lint_offenses" do
  subject(:tree) { Kouyou::HTML::Div.new[Kouyou::HTML::P.new["Hi"]] }

  let(:rule) do
    Class.new(Kouyou::Linter::Rule) do
      def check(element, path) = (offense(element, path, "no <p>, please") if element.tag == "p")
    end
  end

  context "with the default rules" do
    it { is_expected.to have_no_lint_offenses }
  end

  context "with a rule the tree breaks" do
    it "fails, listing each offense" do
      expect { expect(tree).to have_no_lint_offenses(rules: [rule]) }
        .to raise_error(RSpec::Expectations::ExpectationNotMetError,
                        "expected no lint offenses, found 1:\n  div > p: no <p>, please")
    end
  end

  context "when negated" do
    it "passes with offenses" do
      expect(tree).not_to have_no_lint_offenses(rules: [rule])
    end

    it "fails without any" do
      expect { expect(tree).not_to have_no_lint_offenses }
        .to raise_error(RSpec::Expectations::ExpectationNotMetError, "expected lint offenses, found none")
    end
  end
end
