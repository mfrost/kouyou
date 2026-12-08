# frozen_string_literal: true

require "kouyou/linter"

RSpec.describe Kouyou::Linter::Path do
  subject(:path) { described_class.new(ancestors: [card, form, label, span]) }

  let(:card) { Fixtures::Card.new(title: "One") }
  let(:form) { Kouyou::HTML::Form.new }
  let(:label) { Kouyou::HTML::Label.new }
  let(:span) { Kouyou::HTML::Span.new }

  describe "#parent" do
    it("is the nearest element") { expect(path.parent).to be(span) }

    context "with a component nearest" do
      subject(:path) { described_class.new(ancestors: [form, card]) }

      it("skips it") { expect(path.parent).to be(form) }
    end

    context "with nothing above" do
      subject(:path) { described_class.new(ancestors: []) }

      it { expect(path.parent).to be_nil }
    end
  end

  describe "#elements" do
    it("lists the elements, nearest first") { expect(path.elements).to eq([span, label, form]) }
  end

  describe "#closest" do
    it("finds the nearest element with one of the tags") { expect(path.closest("button", "form")).to be(form) }

    it("is nil when none is above") { expect(path.closest("button")).to be_nil }
  end

  describe "#inside?" do
    it("is true below an element with the tag") { expect(path).to be_inside("label") }

    it("is false otherwise") { expect(path).not_to be_inside("a") }
  end

  describe "#with" do
    it "adds a node below" do
      expect(path.with(Kouyou::HTML::Em.new).ancestors.size).to eq(5)
    end

    it "leaves the path unchanged" do
      path.with(Kouyou::HTML::Em.new)

      expect(path.ancestors.size).to eq(4)
    end
  end

  describe "#to_s" do
    it("names tags and components") { expect(path.to_s).to eq("Fixtures::Card > form > label > span") }
  end
end
