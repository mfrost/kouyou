# frozen_string_literal: true

RSpec.describe Kouyou::Attribute::Value do
  subject(:value) { described_class.from(given) }

  let(:given) { "Hidden" }

  describe ".from" do
    context "with text" do
      it { is_expected.to eq("Hidden") }
    end

    context "with true" do
      let(:given) { true }

      it { is_expected.to be_bare }
    end

    context "with nil" do
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end
  end

  describe ".new" do
    it { is_expected.to be_frozen }
  end

  describe "#to_s" do
    it("is the text") { expect(value.to_s).to eq("Hidden") }

    context "when bare" do
      let(:given) { true }

      it("is empty") { expect(value.to_s).to eq("") }
    end

    context "when omitted" do
      let(:given) { nil }

      it("is empty") { expect(value.to_s).to eq("") }
    end
  end

  describe "#keyword?" do
    context "with a keyword in another case" do
      it { is_expected.to be_keyword("text", "hidden") }
    end

    context "with other keywords" do
      it { is_expected.not_to be_keyword("text") }
    end

    context "when bare" do
      let(:given) { true }

      it("is the empty keyword") { is_expected.to be_keyword("") }
    end

    context "when omitted" do
      let(:given) { nil }

      it("is no keyword") { is_expected.not_to be_keyword("") }
    end
  end

  describe "#tokens" do
    subject { value.tokens }

    context "with ASCII whitespace" do
      let(:given) { " allow-scripts\tallow-forms\n" }

      it { is_expected.to eq(%w[allow-scripts allow-forms]) }
    end

    context "when bare" do
      let(:given) { true }

      it { is_expected.to be_empty }
    end

    context "when omitted" do
      let(:given) { nil }

      it { is_expected.to be_empty }
    end
  end

  describe "#token?" do
    let(:given) { "allow-forms Allow-Scripts" }

    context "with a token in another case" do
      it { is_expected.to be_token("allow-scripts") }
    end

    context "with a token it doesn't have" do
      it { is_expected.not_to be_token("allow-same-origin") }
    end

    context "with the whole text" do
      it { is_expected.not_to be_token("allow-forms allow-scripts") }
    end
  end

  describe "#==" do
    context "with the same text" do
      it { is_expected.to eq(described_class.from("Hidden")) }
    end

    context "with the text in another case" do
      it { is_expected.not_to eq("hidden") }
    end

    context "when bare, with empty text" do
      let(:given) { true }

      it { is_expected.to eq(described_class.from("")) }
    end

    context "when omitted, with empty text" do
      let(:given) { nil }

      it { is_expected.not_to eq("") }
    end
  end

  describe "#eql?" do
    context "with the same text" do
      it { is_expected.to eql(described_class.from("Hidden")) }
    end

    context "with a String" do
      it { is_expected.not_to eql("Hidden") }
    end
  end

  describe "#hash" do
    context "when bare, with empty text" do
      let(:given) { true }

      it("is the same Hash key") { expect({ described_class.from("") => 1 }[value]).to eq(1) }
    end
  end

  describe "#inspect" do
    it { expect(value.inspect).to eq('#<Kouyou::Attribute::Value "Hidden">') }

    context "when bare" do
      let(:given) { true }

      it { expect(value.inspect).to eq("#<Kouyou::Attribute::Value bare>") }
    end
  end
end
