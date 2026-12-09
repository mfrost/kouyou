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

  describe "#id?" do
    let(:tree) { Kouyou::HTML::Div.new(id: "a")[Kouyou::HTML::P.new(id: "b"), Kouyou::HTML::P.new(id: "")] }

    it("is true for an element's id") { expect(document.id?("b")).to be(true) }

    it("is false for another") { expect(document.id?("c")).to be(false) }

    it("is false for an empty id") { expect(document.id?("")).to be(false) }
  end

  describe "#each_duplicate_id" do
    let(:tree) { Kouyou::HTML::Div.new(id: "a")[Kouyou::HTML::P.new(id: "a"), Kouyou::HTML::P.new(ID: "a")] }

    it "yields each element after the first with the id" do
      expect(document.each_duplicate_id.map { |id, element, path, _| "#{id}: #{path.with(element)}" })
        .to eq(["a: div > p", "a: div > p"])
    end

    it "yields where the first is" do
      expect(document.each_duplicate_id.map { |*, first| first.to_s }).to eq(%w[div div])
    end

    context "with unique ids" do
      let(:tree) { Kouyou::HTML::Div.new(id: "a")[Kouyou::HTML::P.new(id: "b")] }

      it { expect(document.each_duplicate_id.to_a).to be_empty }
    end
  end
end
