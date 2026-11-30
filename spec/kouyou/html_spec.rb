# frozen_string_literal: true

RSpec.describe Kouyou::HTML do
  describe Kouyou::HTML::H1 do
    subject(:element) { described_class.new }

    it { is_expected.to be_a(Kouyou::Element) }

    it "has its tag" do
      expect(element.tag).to eq("h1")
    end
  end

  describe Kouyou::HTML::Template do
    subject(:element) { described_class.new }

    it "has the tag template" do
      expect(element.tag).to eq("template")
    end
  end

  describe Kouyou::HTML::Br do
    subject(:element) { described_class.new }

    it { is_expected.to be_a(Kouyou::VoidElement) }
  end

  describe "TAGS" do
    subject(:tags) { described_class::TAGS }

    it "finds element classes by tag name" do
      expect(tags["span"]).to be(Kouyou::HTML::Span)
    end

    it "finds void element classes too" do
      expect(tags["input"]).to be(Kouyou::HTML::Input)
    end
  end
end
