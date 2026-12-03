# frozen_string_literal: true

RSpec.describe Kouyou::HTML::Elements do
  subject(:node) { builder.instance_exec(&template) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  describe "an element method" do
    context "without arguments" do
      let(:template) { -> { div } }

      it { is_expected.to be_a(Kouyou::HTML::Div) }
    end

    context "with attributes" do
      let(:template) { -> { div(class: "card") } }

      it("parses them") { expect(node.attributes.to_h).to eq("class" => "card") }
    end

    context "with children given by []" do
      let(:template) { -> { ul[li["a"], li["b"]] } }

      it("nests them") { expect(node.to_html).to eq("<ul><li>a</li><li>b</li></ul>") }
    end

    context "with children as an argument" do
      let(:template) { -> { ul([li["a"]]) } }

      it "raises Kouyou::ArgumentError" do
        expect { node }.to raise_error(Kouyou::ArgumentError, /attributes must be a Hash, got \[/)
      end
    end

    context "for a void element" do
      let(:template) { -> { input(type: "text") } }

      it("builds it") { expect(node.to_html).to eq('<input type="text">') }
    end

    context "for <template>" do
      let(:template) { -> { template } }

      it { is_expected.to be_a(Kouyou::HTML::Template) }
    end

    it "is private" do
      expect(builder).not_to respond_to(:div)
    end
  end

  describe "#tag" do
    context "with a Symbol" do
      let(:template) { -> { tag(:div, class: "card")["Hi"] } }

      it("builds that element") { expect(node.to_html).to eq('<div class="card">Hi</div>') }
    end

    context "with a String" do
      let(:template) { -> { tag("input", type: "text") } }

      it("builds that element") { expect(node.to_html).to eq('<input type="text">') }
    end

    context "when the class's own method shadows the element" do
      let(:builder) do
        Class.new do
          include Kouyou::HTML::Elements

          def title = "Kouyou"
        end.new
      end
      let(:template) { -> { [title, tag(:title)[title]] } }

      it "builds the element all the same" do
        expect(Kouyou::Renderer::HTML.new.render(node)).to eq("Kouyou<title>Kouyou</title>")
      end
    end

    context "with a name that isn't an HTML element" do
      let(:template) { -> { tag(:widget) } }

      it "raises Kouyou::ArgumentError" do
        expect { node }.to raise_error(Kouyou::ArgumentError, ":widget isn't an HTML element")
      end
    end
  end

  describe "#doctype" do
    let(:template) { -> { [doctype, html] } }

    it "is the HTML5 doctype" do
      expect(Kouyou::Renderer::HTML.new.render(node)).to eq("<!doctype html><html></html>")
    end
  end

  describe "#safe" do
    let(:template) { -> { div[safe("<b>ok</b>")] } }

    it "marks markup to render unescaped" do
      expect(node.to_html).to eq("<div><b>ok</b></div>")
    end
  end
end
