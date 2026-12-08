# frozen_string_literal: true

require "kouyou/linter"

RSpec.describe Kouyou::Linter::Document do
  subject(:document) { described_class.new(tree) }

  let(:tree) { Fixtures::Card.new(title: "One")[Kouyou::HTML::P.new["Body", nil, [Kouyou::HTML::Em.new["!"]]]] }

  describe ".new" do
    it { is_expected.to be_frozen }

    context "with a component" do
      let(:builds) { [] }
      let(:tree) do
        reads = builds
        Class.new do
          include Kouyou::Component

          define_method(:children) do
            reads << :built
            Kouyou::HTML::P.new
          end
        end.new
      end

      it "builds its children once" do
        document.to_a
        document.to_a

        expect(builds.size).to eq(1)
      end
    end
  end

  describe "#each" do
    it "yields every element in document order" do
      expect(document.map { |element, _| element.tag }).to eq(%w[article h2 p em])
    end

    it "yields each element's path, components included" do
      expect(document.to_a.last.last.to_s).to eq("Fixtures::Card > article > p")
    end

    it("is an Enumerator without a block") { expect(document.each).to be_an(Enumerator) }

    context "with text, nil or a SafeString" do
      let(:tree) { ["Hi", nil, Kouyou::SafeString.new("<b>")] }

      it("yields nothing") { expect(document.to_a).to be_empty }
    end
  end
end
