# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "Kouyou::Linter attribute rules" do
  subject(:messages) { Kouyou::Linter.new(rules: [rule]).lint(tree).map(&:to_s) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  def build(&) = builder.instance_exec(&)

  describe Kouyou::Linter::UnknownAttribute do
    let(:rule) { described_class }

    context "with an attribute another element takes" do
      let(:tree) { build { div(href: "/") } }

      it { is_expected.to eq(["div: <div> doesn't support the href attribute"]) }
    end

    context "with a misspelled attribute" do
      let(:tree) { build { input(palceholder: "Name") } }

      it { is_expected.to eq(["input: <input> doesn't support the palceholder attribute"]) }
    end

    context "with a name that only starts like an event handler" do
      let(:tree) { build { div("on-x": "1") } }

      it { is_expected.to eq(["div: <div> doesn't support the on-x attribute"]) }
    end

    context "with global, data-*, aria-*, event handler and namespaced attributes" do
      let(:tree) do
        build do
          div(id: "a", class: "b", hidden: true, "data-x": "1", "aria-label": "c",
              onclick: Kouyou::SafeString.new("go()"), "xml:lang": "en")
        end
      end

      it { is_expected.to be_empty }
    end

    context "with the element's own attributes, in any case" do
      let(:tree) { build { [a(HREF: "/", target: "_blank"), input(type: "text", required: true), td(colspan: 2)] } }

      it { is_expected.to be_empty }
    end

    context "with an image with controls" do
      let(:tree) { build { img(src: "a.gif", alt: "A", controls: true) } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::InvalidKeyword do
    let(:rule) { described_class }

    context "with a keyword the attribute doesn't have" do
      let(:tree) { build { div(dir: "left") } }

      it { is_expected.to eq([%(div: dir="left" isn't one of: ltr, rtl, auto)]) }
    end

    context "with a type that belongs to another element" do
      let(:tree) { build { button(type: "email") } }

      it { is_expected.to eq([%(button: type="email" isn't one of: submit, reset, button)]) }
    end

    context "with keywords in another case" do
      let(:tree) { build { [div(dir: "RTL"), input(type: "Email"), form(method: "POST")] } }

      it { is_expected.to be_empty }
    end

    context "with <ol type>, which is case-sensitive" do
      let(:tree) { build { [ol(type: "A"), ol(type: "i"), ol(type: "x")] } }

      it { is_expected.to eq([%(ol: type="x" isn't one of: 1, a, A, i, I)]) }
    end

    context "with a bare attribute whose keywords include the empty string" do
      let(:tree) { build { [div(hidden: true, popover: true), img(crossorigin: true)] } }

      it { is_expected.to be_empty }
    end

    context "with a bare attribute that needs a keyword" do
      let(:tree) { build { img(loading: true) } }

      it { is_expected.to eq([%(img: loading="" isn't one of: lazy, eager)]) }
    end

    context "with a type that isn't enumerated" do
      let(:tree) { build { script(type: "module") } }

      it { is_expected.to be_empty }
    end
  end
end
