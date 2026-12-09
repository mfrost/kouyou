# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "Kouyou::Linter accessibility rules" do
  subject(:messages) { Kouyou::Linter.new(rules: [rule]).lint(tree).map(&:to_s) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  def build(&) = builder.instance_exec(&)

  describe Kouyou::Linter::ImageAlt do
    let(:rule) { described_class }

    context "with an image without alt" do
      let(:tree) { build { img(src: "/a.png") } }

      it { is_expected.to eq([%(img: <img> needs alt; use alt="" if it's decorative)]) }
    end

    context "with alt, even empty" do
      let(:tree) { build { [img(src: "/a.png", alt: "A"), img(src: "/b.png", alt: "")] } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::AccessibleName do
    let(:rule) { described_class }

    context "with an empty button and an icon-only link" do
      let(:tree) { build { [button, a(href: "/")[img(src: "/i.svg", alt: ""), " "]] } }

      it "reports both" do
        expect(messages).to eq(
          ["button: <button> has no text or label for assistive technology",
           "a: <a> has no text or label for assistive technology"]
        )
      end
    end

    context "with text, an image's alt, a label or trusted markup" do
      let(:tree) do
        build do
          [button["Save"], a(href: "/")[img(src: "/i.svg", alt: "Home")], button("aria-label": "Close"),
           button[safe("<svg>…</svg>")], a(href: "/")[span[1]]]
        end
      end

      it { is_expected.to be_empty }
    end

    context "with text from a component inside" do
      let(:tree) { Kouyou::HTML::Button.new[Class.new { include Kouyou::Component }.new["Save"]] }

      it { is_expected.to be_empty }
    end

    context "with a link without href" do
      let(:tree) { build { a } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::FormLabel do
    let(:rule) { described_class }

    context "with controls that can't be labelled" do
      let(:tree) { build { div[input(type: "text"), select, textarea] } }

      it "reports each" do
        expect(messages).to eq(
          %w[input select textarea].map do |tag|
            "div > #{tag}: <#{tag}> can't be labelled: wrap it in <label> or give it an id"
          end
        )
      end
    end

    context "with controls labelled, or that don't need it" do
      let(:tree) do
        build do
          [label["Name ", input], input(id: "email"), input("aria-label": "Search"),
           input(type: "hidden"), input(type: "submit", value: "Go")]
        end
      end

      it { is_expected.to be_empty }
    end
  end

  context "with the default rules and an accessible form" do
    subject do
      Kouyou::HTML::Form.new(action: "/s")[
        Kouyou::HTML::Label.new["Query ", Kouyou::HTML::Input.new(type: "search", name: "q")],
        Kouyou::HTML::Button.new["Search"]
      ]
    end

    it { is_expected.to have_no_lint_offenses }
  end

  describe Kouyou::Linter::MetaRefresh do
    let(:rule) { described_class }

    context "with a refresh" do
      let(:tree) { build { meta("http-equiv": "Refresh", content: "0; url=/next") } }

      it { is_expected.to eq([%(meta: http-equiv="refresh" reloads or redirects the page without the reader asking)]) }
    end

    context "with another http-equiv" do
      let(:tree) { build { meta("http-equiv": "content-security-policy", content: "default-src 'self'") } }

      it { is_expected.to be_empty }
    end
  end
end
