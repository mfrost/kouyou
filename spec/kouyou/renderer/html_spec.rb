# frozen_string_literal: true

RSpec.describe Kouyou::Renderer::HTML do
  describe "#render" do
    subject(:html) { described_class.new.render(node) }

    context "with an element" do
      let(:node) { Kouyou::HTML::Div.new }

      it { is_expected.to eq("<div></div>") }
    end

    context "with attributes" do
      let(:node) { Kouyou::HTML::Div.new(id: "x", "data-open": true) }

      it("writes them after the tag") { is_expected.to eq('<div id="x" data-open></div>') }
    end

    context "with a void element" do
      let(:node) { Kouyou::HTML::Input.new(type: "text", required: true) }

      it("writes no closing tag") { is_expected.to eq('<input type="text" required>') }
    end

    context "with children" do
      let(:node) { Kouyou::HTML::Div.new[Kouyou::HTML::H1.new["Hi"], "there"] }

      it("renders them inside the element") { is_expected.to eq("<div><h1>Hi</h1>there</div>") }
    end

    context "with text" do
      let(:node) { %(<b>"&'</b>) }

      it("escapes it") { is_expected.to eq("&lt;b&gt;&quot;&amp;&#39;&lt;/b&gt;") }
    end

    context "with nil" do
      let(:node) { Kouyou::HTML::P.new["a", nil, "b"] }

      it("renders nothing") { is_expected.to eq("<p>ab</p>") }
    end

    context "with symbols and numbers" do
      let(:node) { [:a, 1, 2.5] }

      it("renders them as text") { is_expected.to eq("a12.5") }
    end

    context "with a symbol to escape" do
      let(:node) { :"<b>" }

      it("escapes it") { is_expected.to eq("&lt;b&gt;") }
    end

    context "with a SafeString" do
      let(:node) { Kouyou::SafeString.new("<b>ok</b>") }

      it("renders it unescaped") { is_expected.to eq("<b>ok</b>") }
    end

    # String subclasses stand in for Rails' SafeBuffer.
    context "with an html_safe? String" do
      let(:node) { Class.new(String) { def html_safe? = true }.new("<b>ok</b>") }

      it("renders it unescaped") { is_expected.to eq("<b>ok</b>") }
    end

    context "with a String that isn't html_safe?" do
      let(:node) { Class.new(String) { def html_safe? = false }.new("<b>") }

      it("escapes it") { is_expected.to eq("&lt;b&gt;") }
    end

    context "with a String without html_safe?" do
      let(:node) { Class.new(String).new("<b>") }

      it("escapes it") { is_expected.to eq("&lt;b&gt;") }
    end

    context "with an array" do
      let(:node) { Kouyou::HTML::Ul.new[%w[a b].map { |item| Kouyou::HTML::Li.new[item] }] }

      it("renders each item in order") { is_expected.to eq("<ul><li>a</li><li>b</li></ul>") }
    end

    context "with nested arrays" do
      let(:node) { ["a", ["b", ["c"]]] }

      it("renders them flat") { is_expected.to eq("abc") }
    end

    context "with a component" do
      let(:component_class) do
        Class.new do
          include Kouyou::Node

          def children = Kouyou::HTML::H1.new["Hi"]
        end
      end
      let(:node) { Kouyou::HTML::Header.new[component_class.new] }

      it("renders what it builds in its place") { is_expected.to eq("<header><h1>Hi</h1></header>") }
    end

    context "with a component that builds several nodes" do
      let(:component_class) do
        Class.new do
          include Kouyou::Node

          def children = [Kouyou::HTML::Dt.new["Term"], Kouyou::HTML::Dd.new["Definition"]]
        end
      end
      let(:node) { Kouyou::HTML::Dl.new[component_class.new] }

      it("renders them in order") { is_expected.to eq("<dl><dt>Term</dt><dd>Definition</dd></dl>") }
    end

    context "with a component that builds nothing" do
      let(:node) { Kouyou::HTML::P.new[Class.new { include Kouyou::Node }.new] }

      it("renders nothing in its place") { is_expected.to eq("<p></p>") }
    end

    context "with a value it can't render" do
      let(:node) { Kouyou::HTML::P.new[Object.new] }

      it "raises Kouyou::ArgumentError" do
        expect { html }.to raise_error(Kouyou::ArgumentError, /can't render #<Object/)
      end
    end
  end
end
