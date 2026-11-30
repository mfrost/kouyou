# frozen_string_literal: true

RSpec.describe Kouyou::Component do
  subject(:component) { component_class.new }

  let(:component_class) { Class.new { include Kouyou::Component } }

  it { is_expected.to be_a(Kouyou::Node) }

  context "with children written with element methods" do
    subject(:component) { component_class.new("Kouyou") }

    let(:component_class) do
      Class.new do
        include Kouyou::Component

        def initialize(title) = @title = title

        def children
          hgroup[
            h1[@title],
            p["Autumn leaves"]
          ]
        end
      end
    end

    it "renders them" do
      expect(component.to_html).to eq("<hgroup><h1>Kouyou</h1><p>Autumn leaves</p></hgroup>")
    end
  end

  context "with lists and conditionals" do
    subject(:component) { component_class.new(%w[a b], more: false) }

    let(:component_class) do
      Class.new do
        include Kouyou::Component

        def initialize(items, more:)
          @items = items
          @more = more
        end

        def children
          ul[
            @items.map { |item| li[item] },
            (li["More…"] if @more)
          ]
        end
      end
    end

    it "builds them as expressions" do
      expect(component.to_html).to eq("<ul><li>a</li><li>b</li></ul>")
    end
  end
end
