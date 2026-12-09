# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "Kouyou::Linter reference rules" do
  subject(:messages) { Kouyou::Linter.new(rules: [rule]).lint(tree).map(&:to_s) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  def build(&) = builder.instance_exec(&)

  describe Kouyou::Linter::DuplicateIds do
    let(:rule) { described_class }

    context "with an id used twice" do
      let(:tree) { build { div[h2(id: "title"), section[p(id: "title")]] } }

      it { is_expected.to eq([%(div > section > p: id="title" is already used by div > h2)]) }
    end

    context "with different ids" do
      let(:tree) { build { div[h2(id: "a"), p(id: "b")] } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::MissingReferences do
    let(:rule) { described_class }

    context "with references to ids that aren't there" do
      let(:tree) do
        build { div[label(for: "name"), button("aria-controls": "menu", "aria-describedby": "a b"), p(id: "a")] }
      end

      it "reports each missing id" do
        expect(messages).to eq(
          [
            %(div > label: for refers to id="name", which isn't in the tree),
            %(div > button: aria-controls refers to id="menu", which isn't in the tree),
            %(div > button: aria-describedby refers to id="b", which isn't in the tree)
          ]
        )
      end
    end

    context "with a reference to an id later in the tree" do
      let(:tree) { build { div[label(for: "name")["Name"], input(id: "name")] } }

      it { is_expected.to be_empty }
    end

    it "isn't a default rule" do
      expect(Kouyou::Linter::DEFAULT_RULES).not_to include(described_class)
    end
  end
end
