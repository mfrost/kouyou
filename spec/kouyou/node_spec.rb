# frozen_string_literal: true

RSpec.describe Kouyou::Node do
  subject(:component) { component_class.new }

  # Children are built on the component, so they close over locals, not lets.
  let(:component_class) do
    built = children
    Class.new do
      include Kouyou::Node

      define_method(:children, &built)
    end
  end
  let(:children) { -> { Kouyou::HTML::H1.new["Hi"] } }
  let(:heading) { Kouyou::HTML::H1.new["Hi"] }

  describe "#children" do
    context "when the component doesn't define it" do
      let(:component_class) { Class.new { include Kouyou::Node } }

      it("builds nothing") { expect(component.children).to be_empty }
    end
  end

  describe "#to_html" do
    it "renders what the component builds" do
      expect(component.to_html).to eq("<h1>Hi</h1>")
    end

    context "with state changed since the last render" do
      let(:component_class) do
        Class.new do
          include Kouyou::Node

          attr_writer :name

          def children = Kouyou::HTML::P.new["Hello, ", @name]
        end
      end

      it "renders the new state" do
        component.name = "Ada"
        component.to_html
        component.name = "Grace"

        expect(component.to_html).to eq("<p>Hello, Grace</p>")
      end
    end
  end

  describe "#text_content" do
    let(:children) { -> { Kouyou::HTML::H1.new["Hi, ", Kouyou::HTML::Em.new["you"]] } }

    it("is the text without tags") { expect(component.text_content).to eq("Hi, you") }
  end

  describe "#to_s" do
    it "doesn't render, so interpolating can't build the tree" do
      expect("Title: #{component}").not_to include("<h1>")
    end
  end

  describe "#root" do
    context "with a single element" do
      let(:children) do
        built = heading
        -> { built }
      end

      it("is that element") { expect(component.root).to be(heading) }
    end

    context "with a single element in an Array" do
      let(:children) do
        built = heading
        -> { [built] }
      end

      it("is that element") { expect(component.root).to be(heading) }
    end

    context "with a nested component" do
      let(:inner) do
        built = heading
        Class.new do
          include Kouyou::Node

          define_method(:children) { built }
        end.new
      end
      let(:children) do
        built = inner
        -> { built }
      end

      it("is found through it") { expect(component.root).to be(heading) }
    end

    context "with several nodes" do
      let(:children) { -> { [Kouyou::HTML::Br.new, Kouyou::HTML::Hr.new] } }

      it "raises Kouyou::BuildError" do
        expect { component.root }.to raise_error(Kouyou::BuildError, /builds 2 top-level nodes/)
      end
    end

    context "with nothing" do
      let(:children) { -> {} }

      it "raises Kouyou::BuildError" do
        expect { component.root }.to raise_error(Kouyou::BuildError, /builds 0 top-level nodes/)
      end
    end

    context "with text" do
      let(:children) { -> { "Hi" } }

      it "raises Kouyou::BuildError" do
        expect { component.root }.to raise_error(Kouyou::BuildError, /builds a String at the top level/)
      end
    end
  end
end
