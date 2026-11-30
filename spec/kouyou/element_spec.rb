# frozen_string_literal: true

RSpec.describe Kouyou::Element do
  subject(:element) { Kouyou::HTML::Div.new }

  it { is_expected.to be_a(Kouyou::Node) }

  describe "#root" do
    it "is the element itself" do
      expect(element.root).to be(element)
    end
  end

  describe "#to_html" do
    subject(:element) { Kouyou::HTML::Div.new(id: "x")["Hi"] }

    it "renders the element" do
      expect(element.to_html).to eq('<div id="x">Hi</div>')
    end
  end

  describe ".new" do
    context "without arguments" do
      it "has no attributes" do
        expect(element.attributes).to be_empty
      end

      it "has no children" do
        expect(element.children).to be_empty
      end
    end

    context "with attributes and children" do
      subject(:element) { Kouyou::HTML::Div.new({ id: "x" }, ["Hi"]) }

      it "parses the attributes" do
        expect(element.attributes.to_h).to eq("id" => "x")
      end

      it "keeps the children" do
        expect(element.children).to eq(["Hi"])
      end
    end

    context "with children that aren't an Array" do
      it "raises Kouyou::ArgumentError" do
        expect { Kouyou::HTML::Div.new({}, "Hi") }.to raise_error(Kouyou::ArgumentError, /children must be an Array/)
      end
    end
  end

  describe "#attributes=" do
    context "with a Hash" do
      it "parses it to replace the attributes" do
        element.attributes = { id: "y" }

        expect(element.attributes.to_h).to eq("id" => "y")
      end
    end

    context "with Attributes" do
      let(:attributes) { Kouyou::Attributes.new(id: "y") }

      it "keeps them as they are" do
        element.attributes = attributes

        expect(element.attributes).to be(attributes)
      end
    end
  end

  describe "#children=" do
    it "replaces the children" do
      element.children = ["Bye"]

      expect(element.children).to eq(["Bye"])
    end

    context "with something other than an Array" do
      it "raises Kouyou::ArgumentError" do
        expect { element.children = "Hi" }.to raise_error(Kouyou::ArgumentError, 'children must be an Array, got "Hi"')
      end
    end
  end

  describe "#[]" do
    it "sets the children" do
      expect(element["Hi", "there"].children).to eq(%w[Hi there])
    end

    it "returns the element" do
      expect(element["Hi"]).to be(element)
    end

    it "replaces earlier children" do
      expect(element["Hi"]["Bye"].children).to eq(["Bye"])
    end
  end
end

RSpec.describe Kouyou::VoidElement do
  subject(:input) { Kouyou::HTML::Input.new }

  let(:refusal) { "<input> is a void element and can't have children" }

  describe ".new" do
    context "with children" do
      it "raises Kouyou::ArgumentError" do
        expect { Kouyou::HTML::Input.new({}, ["text"]) }.to raise_error(Kouyou::ArgumentError, refusal)
      end
    end
  end

  describe "#children=" do
    context "with children" do
      it "raises Kouyou::ArgumentError" do
        expect { input.children = ["text"] }.to raise_error(Kouyou::ArgumentError, refusal)
      end
    end

    context "with something other than an Array" do
      it "raises Kouyou::ArgumentError" do
        expect { input.children = "text" }.to raise_error(Kouyou::ArgumentError, refusal)
      end
    end

    context "with none" do
      it "keeps none" do
        input.children = []

        expect(input.children).to be_empty
      end
    end
  end

  describe "#[]" do
    context "with children" do
      it "raises Kouyou::ArgumentError" do
        expect { input["text"] }.to raise_error(Kouyou::ArgumentError, refusal)
      end
    end
  end
end
