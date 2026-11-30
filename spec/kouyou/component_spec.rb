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

RSpec.describe Kouyou::Component, "#[]" do
  subject(:card) { Fixtures::Card.new(title: "One") }

  it "returns the component" do
    expect(card["Body"]).to be(card)
  end

  context "with content" do
    it "places it where the component's children say" do
      card[Kouyou::HTML::P.new["Body"], "fin"]

      expect(card.to_html).to eq('<article class="card"><h2>One</h2><p>Body</p>fin</article>')
    end
  end

  context "with content given twice" do
    it "keeps the second" do
      card["First"]["Second"]

      expect(card.to_html).to eq('<article class="card"><h2>One</h2>Second</article>')
    end
  end

  context "with content given after a render" do
    it "renders it next time" do
      card.to_html
      card["Body"]

      expect(card.to_html).to eq('<article class="card"><h2>One</h2>Body</article>')
    end
  end

  context "without content" do
    it "places nothing" do
      expect(card.to_html).to eq('<article class="card"><h2>One</h2></article>')
    end
  end

  context "for a component without children of its own" do
    subject(:card) { Class.new { include Kouyou::Component }.new }

    it "renders the content" do
      expect(card["Hi"].to_html).to eq("Hi")
    end
  end
end
