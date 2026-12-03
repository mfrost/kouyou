# frozen_string_literal: true

RSpec.describe Kouyou::Attribute do
  subject(:attribute) { described_class.new(name, given) }

  let(:name) { :title }
  let(:given) { "Hi" }

  describe ".new" do
    it { is_expected.to be_frozen }

    context "with an unsafe name" do
      let(:name) { "x onload" }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, 'unsafe attribute name: "x onload"')
      end
    end

    context "with a name that isn't a String or Symbol" do
      let(:name) { 1 }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, /must be Strings or Symbols, got 1/)
      end
    end

    context "with a Hash value" do
      let(:name) { :data }
      let(:given) { { id: 1 } }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, /data can't take a Hash: write each/)
      end
    end
  end

  describe "#name" do
    subject { attribute.name }

    context "with a Symbol" do
      let(:name) { :"aria-label" }

      it("is its name") { is_expected.to eq("aria-label") }
    end

    context "with a String" do
      let(:name) { "data-menu_target" }

      it("is the String as given") { is_expected.to eq("data-menu_target") }
    end
  end

  describe "#value" do
    subject(:value) { attribute.value }

    context "with text" do
      it("keeps it") { is_expected.to eq("Hi") }
    end

    context "with a Symbol" do
      let(:given) { :_blank }

      it("is its name") { is_expected.to eq("_blank") }
    end

    context "with a number" do
      let(:given) { 1 }

      it("is it as text") { is_expected.to eq("1") }
    end

    context "with an Array" do
      let(:given) { ["card", nil, false, [:card__title, "wide"]] }

      it("joins a token list") { is_expected.to eq("card card__title wide") }
    end

    context "with nil" do
      let(:given) { nil }

      it { is_expected.to be_nil }
    end

    context "with a boolean attribute" do
      let(:name) { :hidden }

      context "when true" do
        let(:given) { true }

        it { is_expected.to be(true) }
      end

      context "when false" do
        let(:given) { false }

        it { is_expected.to be_nil }
      end
    end

    context "with a true/false attribute" do
      %w[contenteditable draggable spellcheck writingsuggestions].each do |attribute_name|
        context "named #{attribute_name}" do
          let(:name) { attribute_name }

          context "when true" do
            let(:given) { true }

            it("is \"true\"") { is_expected.to eq("true") }
          end

          context "when false" do
            let(:given) { false }

            it("is \"false\"") { is_expected.to eq("false") }
          end
        end
      end
    end

    context "with an aria-* attribute" do
      let(:name) { :"aria-expanded" }

      context "when true" do
        let(:given) { true }

        it("is \"true\"") { is_expected.to eq("true") }
      end

      context "when false" do
        let(:given) { false }

        it("is \"false\"") { is_expected.to eq("false") }
      end
    end

    context "with translate" do
      let(:name) { :translate }

      context "when true" do
        let(:given) { true }

        it("is yes") { is_expected.to eq("yes") }
      end

      context "when false" do
        let(:given) { false }

        it("is no") { is_expected.to eq("no") }
      end
    end

    %i[autocorrect autocomplete].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }

        context "when true" do
          let(:given) { true }

          it("is on") { is_expected.to eq("on") }
        end

        context "when false" do
          let(:given) { false }

          it("is off") { is_expected.to eq("off") }
        end
      end
    end

    context "with a keyword attribute's name in another case" do
      let(:name) { "ARIA-Pressed" }
      let(:given) { false }

      it("is the keyword") { is_expected.to eq("false") }
    end

    context "with nil for a keyword attribute" do
      let(:name) { :draggable }
      let(:given) { nil }

      it { is_expected.to be_nil }
    end

    context "with a data attribute" do
      let(:name) { :"data-open" }

      context "when true" do
        let(:given) { true }

        it("is boolean") { is_expected.to be(true) }
      end

      context "when false" do
        let(:given) { false }

        it("is left out") { is_expected.to be_nil }
      end
    end
  end

  describe "#omitted?" do
    context "with a value" do
      it { is_expected.not_to be_omitted }
    end

    context "with nil" do
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end

    context "with false for a boolean attribute" do
      let(:name) { :hidden }
      let(:given) { false }

      it { is_expected.to be_omitted }
    end
  end

  describe "#to_html" do
    subject(:html) { attribute.to_html }

    context "with text" do
      let(:given) { %(<"a"> & 'b') }

      it("writes it escaped, after a space") { is_expected.to eq(' title="&lt;&quot;a&quot;&gt; &amp; &#39;b&#39;"') }
    end

    context "with a character reference in the text" do
      let(:given) { "R&eacute;sum&eacute;" }

      it("keeps it as text") { is_expected.to eq(' title="R&amp;eacute;sum&amp;eacute;"') }
    end

    context "with true" do
      let(:name) { :required }
      let(:given) { true }

      it("writes a bare attribute") { is_expected.to eq(" required") }
    end

    context "with false for draggable" do
      let(:name) { :draggable }
      let(:given) { false }

      it("writes the keyword") { is_expected.to eq(' draggable="false"') }
    end

    context "when omitted" do
      let(:given) { nil }

      it("writes nothing") { is_expected.to eq("") }
    end
  end

  describe "#==" do
    it "is true for the same name and value" do
      expect(attribute).to eq(described_class.new("title", :Hi))
    end

    it "is false for another value" do
      expect(attribute).not_to eq(described_class.new(:title, "Bye"))
    end

    it "is false for another name" do
      expect(attribute).not_to eq(described_class.new(:alt, "Hi"))
    end

    it "finds an equal attribute as a Hash key" do
      expect({ attribute => 1 }[described_class.new("title", "Hi")]).to eq(1)
    end
  end

  describe "#inspect" do
    it "shows the attribute as written" do
      expect(attribute.inspect).to eq('#<Kouyou::Attribute title="Hi">')
    end
  end
end
