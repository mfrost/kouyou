# frozen_string_literal: true

RSpec.describe Kouyou::Attribute::Name do
  subject(:name) { described_class.new(given) }

  let(:given) { "viewBox" }

  describe ".new" do
    it { is_expected.to be_frozen }

    context "with an unsafe name" do
      let(:given) { "x><script" }

      it "raises Kouyou::ArgumentError" do
        expect { name }.to raise_error(Kouyou::ArgumentError, /unsafe attribute name/)
      end
    end

    context "with a name that isn't a String or Symbol" do
      let(:given) { 1 }

      it "raises Kouyou::ArgumentError" do
        expect { name }.to raise_error(Kouyou::ArgumentError, /must be Strings or Symbols/)
      end
    end
  end

  describe ".from" do
    context "with a Name" do
      it("keeps it") { expect(described_class.from(name)).to be(name) }
    end

    context "with a Symbol" do
      it("parses it") { expect(described_class.from(:title)).to eq(described_class.new("title")) }
    end
  end

  describe "#to_s" do
    it("is the name as written") { expect(name.to_s).to eq("viewBox") }

    it("is the name in interpolation") { expect("#{name}=").to eq("viewBox=") }
  end

  describe "#==" do
    context "with a Name in another case" do
      it { is_expected.to eq(described_class.new("VIEWBOX")) }
    end

    context "with a String in another case" do
      it { is_expected.to eq("viewbox") }
    end

    context "in a list of Strings" do
      it("is found") { expect(%w[class viewbox]).to include(name) }
    end

    context "with another name" do
      it { is_expected.not_to eq("viewTarget") }
    end

    context "with a Symbol" do
      it { is_expected.not_to eq(:viewBox) }
    end
  end

  describe "#eql?" do
    context "with a Name in another case" do
      it { is_expected.to eql(described_class.new("VIEWBOX")) }
    end

    context "with a String" do
      it { is_expected.not_to eql("viewBox") }
    end
  end

  describe "#hash" do
    context "with a Name in another case" do
      it("is the same Hash key") { expect({ described_class.new("VIEWBOX") => 1 }[name]).to eq(1) }
    end
  end

  describe "#event_handler?" do
    %w[onclick ONLOAD on_click].each do |handler|
      context "with #{handler}" do
        let(:given) { handler }

        it { is_expected.to be_event_handler }
      end
    end

    %w[on on-x one-time-code title].each do |other|
      context "with #{other}" do
        let(:given) { other }

        it { is_expected.not_to be_event_handler }
      end
    end
  end

  describe "#url_list?" do
    context "with values" do
      let(:given) { "Values" }

      it { is_expected.to be_url_list }
    end

    context "with another URL" do
      let(:given) { "href" }

      it { is_expected.not_to be_url_list }
    end
  end

  describe "#token_list?" do
    context "with class, in another case" do
      let(:given) { "CLASS" }

      it { is_expected.to be_token_list }
    end

    context "with for" do
      let(:given) { "for" }

      it { is_expected.not_to be_token_list }
    end
  end

  describe "#data?" do
    context "with data-*" do
      let(:given) { "Data-Id" }

      it { is_expected.to be_data }
    end

    context "with another name" do
      it { is_expected.not_to be_data }
    end
  end

  describe "#aria?" do
    context "with aria-*" do
      let(:given) { "aria-label" }

      it { is_expected.to be_aria }
    end

    context "with another name" do
      it { is_expected.not_to be_aria }
    end
  end

  describe "#namespaced?" do
    context "with a prefix" do
      let(:given) { "xml:lang" }

      it { is_expected.to be_namespaced }
    end

    context "without one" do
      it { is_expected.not_to be_namespaced }
    end
  end

  describe "#true_false_keywords" do
    subject { name.true_false_keywords }

    context "with translate" do
      let(:given) { "Translate" }

      it { is_expected.to eq(%w[yes no]) }
    end

    context "with aria-*" do
      let(:given) { "aria-hidden" }

      it { is_expected.to eq(%w[true false]) }
    end

    context "with a boolean attribute" do
      let(:given) { "hidden" }

      it { is_expected.to be_nil }
    end
  end

  describe "#inspect" do
    it { expect(name.inspect).to eq("#<Kouyou::Attribute::Name viewBox>") }
  end
end
