# frozen_string_literal: true

RSpec.describe Kouyou::ComponentAliases do
  subject(:page) { page_class.new }

  let(:page_class) do
    Class.new do
      include Kouyou::Component

      alias_component :card, Fixtures::Card

      def children = card(title: "One")[p["Body"]]
    end
  end

  describe "#alias_component" do
    it "defines a method that builds the component" do
      expect(page.to_html).to eq('<article class="card"><h2>One</h2><p>Body</p></article>')
    end

    it "makes the method private" do
      expect(page).not_to respond_to(:card)
    end

    it "returns the name" do
      expect(Class.new { include Kouyou::Component }.alias_component("card", Fixtures::Card)).to eq(:card)
    end

    it "keeps the method to the class that declares it" do
      expect(Class.new { include Kouyou::Component }.private_method_defined?(:card)).to be(false)
    end

    context "with an element's name" do
      let(:page_class) do
        Class.new do
          include Kouyou::Component

          alias_component :button, Fixtures::Card

          def children = [button(title: "One"), tag(:button)["Go"]]
        end
      end

      it "wins over the element, which tag still builds" do
        expect(page.to_html).to eq('<article class="card"><h2>One</h2></article><button>Go</button>')
      end
    end

    context "when declared in a module the class includes" do
      let(:aliases) do
        Module.new do
          extend Kouyou::ComponentAliases

          alias_component :card, Fixtures::Card
        end
      end
      let(:page_class) do
        shared = aliases
        Class.new do
          include Kouyou::Component
          include shared

          def children = card(title: "One")
        end
      end

      it "shares the alias" do
        expect(page.to_html).to eq('<article class="card"><h2>One</h2></article>')
      end
    end
  end
end
