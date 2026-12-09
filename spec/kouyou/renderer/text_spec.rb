# frozen_string_literal: true

RSpec.describe Kouyou::Renderer::Text do
  describe "#render" do
    subject(:text) { described_class.new.render(node) }

    context "with nested elements" do
      let(:node) { Kouyou::HTML::P.new["One ", Kouyou::HTML::Em.new["two"], " three"] }

      it("joins their text in order") { is_expected.to eq("One two three") }
    end

    context "with text that would be escaped as HTML" do
      let(:node) { Kouyou::HTML::P.new["a < b & c"] }

      it("keeps it as written") { is_expected.to eq("a < b & c") }
    end

    context "with Symbols and numbers" do
      let(:node) { [:ok, " ", 3] }

      it { is_expected.to eq("ok 3") }
    end

    context "with a void element" do
      let(:node) { Kouyou::HTML::P.new["a", Kouyou::HTML::Br.new, "b"] }

      it("adds nothing for it") { is_expected.to eq("ab") }
    end

    context "with a component" do
      let(:node) { Fixtures::Card.new(title: "One")["Body"] }

      it("reads what it builds") { is_expected.to eq("OneBody") }
    end

    context "with nil" do
      let(:node) { [nil, "a", nil] }

      it { is_expected.to eq("a") }
    end

    context "with trusted markup" do
      let(:node) { Kouyou::SafeString.new("<b>bold</b>") }

      it("includes it as written") { is_expected.to eq("<b>bold</b>") }
    end

    context "with something it can't render" do
      let(:node) { Object.new }

      it "raises Kouyou::ArgumentError" do
        expect { text }.to raise_error(Kouyou::ArgumentError, /can't render/)
      end
    end
  end
end
