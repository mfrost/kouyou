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

  describe ".from" do
    context "with Attributes" do
      it("keeps them") { expect(described_class.from(attributes)).to be(attributes) }
    end

    context "with a Hash" do
      it("parses it") { expect(described_class.from(id: "x", hidden: true)).to eq(attributes) }
    end
  end

  describe "#merge" do
    subject(:merged) { attributes.merge(other) }

    let(:given) { { id: "a", class: "btn", hidden: true } }

    context "with new attributes" do
      let(:other) { { role: "menu" } }

      it("adds them") { expect(merged.to_h).to eq("id" => "a", "class" => "btn", "hidden" => true, "role" => "menu") }
    end

    context "with an attribute both have" do
      let(:other) { { id: "b" } }

      it("replaces it") { expect(merged[:id].value).to eq("b") }

      it "leaves the receiver unchanged" do
        merged

        expect(attributes[:id].value).to eq("a")
      end
    end

    context "with Attributes" do
      let(:other) { described_class.new(id: "b") }

      it("merges them the same way") { expect(merged[:id].value).to eq("b") }
    end

    context "with class" do
      let(:other) { { class: "wide  btn" } }

      it("combines the tokens without repeats") { expect(merged[:class].value).to eq("btn wide") }
    end

    context "with other token lists" do
      let(:given) { { rel: "noopener", "aria-describedby": "hint", "data-action": "a#b" } }
      let(:other) { { rel: "noreferrer", "aria-describedby": "error", "data-action": "c#d" } }

      it "combines them too" do
        expect(merged.to_h).to eq("rel" => "noopener noreferrer", "aria-describedby" => "hint error",
                                  "data-action" => "a#b c#d")
      end
    end

    context "with a token list's name in another case" do
      let(:other) { { "CLASS" => "wide" } }

      # The browser would keep only the first.
      it("combines them") { expect(merged.to_h).to include("class" => "btn wide") }
    end

    context "with nil or false" do
      let(:other) { { id: nil, hidden: false } }

      it("removes those attributes") { expect(merged.to_h).to eq("class" => "btn") }
    end

    context "with false for a keyword attribute" do
      let(:given) { { draggable: true } }
      let(:other) { { draggable: false } }

      it("replaces it with the keyword") { expect(merged[:draggable].value).to eq("false") }
    end

    context "with something other than a Hash or Attributes" do
      let(:other) { ["x"] }

      it "raises Kouyou::ArgumentError" do
        expect { merged }.to raise_error(Kouyou::ArgumentError, 'attributes must be a Hash, got ["x"]')
      end
    end

    context "when merging the same attributes twice" do
      let(:other) { { class: "menu-trigger", "data-menu-target": "trigger", id: "m" } }

      it("gives the same result") { expect(merged.merge(other)).to eq(merged) }
    end

    context "with a trusted value" do
      let(:given) { {} }
      let(:other) { { onclick: Kouyou::SafeString.new("go()") } }

      it("keeps it trusted") { expect(merged[:onclick]).to be_trusted }
    end

    context "with a block" do
      subject(:merged) { attributes.merge(other) { |name, _old, new, kouyou| name == "class" ? new : kouyou } }

      let(:other) { { class: "wide", id: "b" } }

      it("uses its choice") { expect(merged[:class].value).to eq("wide") }

      it("can leave Kouyou's choice") { expect(merged[:id].value).to eq("b") }
    end

    context "with a block that gets the values" do
      it "yields the name, both values and Kouyou's choice" do
        expect { |block| attributes.merge({ class: "wide" }, &block) }
          .to yield_with_args("class", "btn", "wide", "btn wide")
      end
    end

    context "with a block that returns nil" do
      subject(:merged) { attributes.merge(other) { nil } }

      let(:other) { { id: "b" } }

      it("removes the attribute") { expect(merged[:id]).to be_nil }
    end

    context "with a block that keeps a trusted value" do
      subject(:merged) { attributes.merge(other) { |_name, _old, new| new } }

      let(:given) { { onclick: Kouyou::SafeString.new("a()") } }
      let(:other) { { onclick: Kouyou::SafeString.new("b()") } }

      it("keeps it trusted") { expect(merged[:onclick]).to be_trusted }
    end
  end

  describe "#[]" do
    it "finds an attribute by Symbol" do
      expect(attributes[:id]).to eq(Kouyou::Attribute.new(:id, "x"))
    end

    it "finds an attribute by String" do
      expect(attributes["hidden"]).to eq(Kouyou::Attribute.new(:hidden, true))
    end

    it "finds an attribute ignoring ASCII case" do
      expect(attributes["ID"]).to eq(Kouyou::Attribute.new(:id, "x"))
    end

    it "is nil for an attribute it doesn't have" do
      expect(attributes[:title]).to be_nil
    end

    it "is nil for a name no attribute can have" do
      expect(attributes["a b"]).to be_nil
    end
  end

  describe "#fetch" do
    it "finds an attribute" do
      expect(attributes.fetch(:ID)).to eq(Kouyou::Attribute.new(:id, "x"))
    end

    context "without the attribute" do
      it("is an omitted one") { expect(attributes.fetch(:title)).to be_omitted }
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

    context "with names in another case" do
      it { is_expected.to eq(described_class.new(ID: "x", HIDDEN: true)) }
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
