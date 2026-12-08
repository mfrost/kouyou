# frozen_string_literal: true

require "kouyou/linter"

RSpec.describe Kouyou::Linter do
  subject(:offenses) { Kouyou::Linter.new(rules: [rule]).lint(tree) }

  # Reports every element, so the specs can see what the walk visits.
  let(:rule) do
    Class.new(Kouyou::Linter::Rule) do
      def check(element, path) = offense(element, path, "seen")
    end
  end
  let(:tree) { Fixtures::Card.new(title: "One")[Kouyou::HTML::P.new["Body", nil, [Kouyou::HTML::Em.new["!"]]]] }

  describe "#lint" do
    it "checks every element in document order" do
      expect(offenses.map { |offense| offense.element.tag }).to eq(%w[article h2 p em])
    end

    it "gives each element its path, components included" do
      expect(offenses.last.path.ancestors.map { |node| node.class.name }).to eq(
        %w[Fixtures::Card Kouyou::HTML::Article Kouyou::HTML::P]
      )
    end

    it "names the rule" do
      expect(offenses.map(&:rule).uniq).to eq([rule])
    end

    it "lints with each rule in turn" do
      offenses = Kouyou::Linter.new(rules: [rule, rule]).lint(tree)

      expect(offenses.map { |offense| offense.element.tag }).to eq(%w[article h2 p em article h2 p em])
    end

    context "with a rule that looks at the whole tree" do
      let(:rule) do
        Class.new(Kouyou::Linter::Rule) do
          def lint(document) = [offense(*document.to_a.last, "last of #{document.count}")]
        end
      end

      it "gives it every element at once" do
        expect(offenses.map(&:to_s)).to eq(["Fixtures::Card > article > p > em: last of 4"])
      end
    end

    context "with text, nil or a SafeString at the top" do
      let(:tree) { ["Hi", nil, Kouyou::SafeString.new("<b>")] }

      it("finds nothing") { is_expected.to be_empty }
    end

    context "without rules" do
      subject(:offenses) { Kouyou::Linter.new.lint(tree) }

      it("finds nothing") { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::Offense do
    subject(:offense) { offenses.last }

    it "shows its path and message" do
      expect(offense.to_s).to eq("Fixtures::Card > article > p > em: seen")
    end

    context "under an anonymous component" do
      let(:tree) { Class.new { include Kouyou::Component }.new[Kouyou::HTML::Em.new] }

      it "names it generically" do
        expect(offense.to_s).to eq("(component) > em: seen")
      end
    end
  end
end
