# frozen_string_literal: true

RSpec.describe Kouyou::Attributes do
  subject(:attributes) { described_class.new(given) }

  let(:given) { { id: "x", hidden: true } }

  describe ".new" do
    it { is_expected.to be_frozen }

    context "with attributes that are left out" do
      let(:given) { { hidden: false, title: nil, id: "x" } }

      it "drops them" do
        expect(attributes.to_h).to eq("id" => "x")
      end
    end

    context "with something other than a Hash" do
      let(:given) { ["Hi"] }

      it "raises Kouyou::ArgumentError" do
        expect { attributes }.to raise_error(Kouyou::ArgumentError, 'attributes must be a Hash, got ["Hi"]')
      end
    end

    context "with an attribute Attribute refuses" do
      let(:given) { { "x onload" => "y" } }

      it "raises Kouyou::ArgumentError" do
        expect { attributes }.to raise_error(Kouyou::ArgumentError, 'unsafe attribute name: "x onload"')
      end
    end
  end

  describe "#[]" do
    it "finds an attribute by Symbol" do
      expect(attributes[:id]).to eq(Kouyou::Attribute.new(:id, "x"))
    end

    it "finds an attribute by String" do
      expect(attributes["hidden"]).to eq(Kouyou::Attribute.new(:hidden, true))
    end

    it "is nil for an attribute it doesn't have" do
      expect(attributes[:title]).to be_nil
    end
  end

  describe "#each" do
    it "yields each attribute in the order given" do
      expect { |block| attributes.each(&block) }
        .to yield_successive_args(Kouyou::Attribute.new(:id, "x"), Kouyou::Attribute.new(:hidden, true))
    end

    it "is Enumerable" do
      expect(attributes.map(&:name)).to eq(%w[id hidden])
    end
  end

  describe "#to_h" do
    it "maps names to values" do
      expect(attributes.to_h).to eq("id" => "x", "hidden" => true)
    end
  end

  describe "#empty?" do
    context "with nothing to write" do
      let(:given) { { hidden: false, title: nil } }

      it { is_expected.to be_empty }
    end

    context "with an attribute" do
      it { is_expected.not_to be_empty }
    end
  end

  describe "#==" do
    it "is true for the same attributes" do
      expect(attributes).to eq(described_class.new("id" => "x", hidden: true, title: nil))
    end

    it "is true in another order" do
      expect(attributes).to eq(described_class.new(hidden: true, id: "x"))
    end

    it "is false for other values" do
      expect(attributes).not_to eq(described_class.new(id: "y", hidden: true))
    end

    it "is false for a Hash" do
      expect(attributes).not_to eq("id" => "x", "hidden" => true)
    end

    it "finds equal attributes as a Hash key" do
      expect({ attributes => 1 }[described_class.new(hidden: true, id: "x")]).to eq(1)
    end
  end

  describe "#inspect" do
    it "shows the attributes as written" do
      expect(attributes.inspect).to eq('#<Kouyou::Attributes id="x" hidden>')
    end
  end

  describe "#to_html" do
    subject(:html) { attributes.to_html }

    context "with attributes" do
      it("writes each after a space") { is_expected.to eq(' id="x" hidden') }
    end

    context "with none" do
      let(:given) { {} }

      it("writes nothing") { is_expected.to eq("") }
    end
  end
end
