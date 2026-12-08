# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "Kouyou::Linter structure rules" do
  subject(:messages) { Kouyou::Linter.new(rules: [rule]).lint(tree).map(&:to_s) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  def build(&) = builder.instance_exec(&)

  describe Kouyou::Linter::ParagraphContent do
    let(:rule) { described_class }

    context "with a block element in a <p>" do
      let(:tree) { build { p[span["a"], div["b"]] } }

      it { is_expected.to eq(["p > div: <div> can't be inside <p>; the browser closes the <p> first"]) }
    end

    context "with one deeper inside the <p>" do
      let(:tree) { build { p[span[ul]] } }

      it { is_expected.to eq(["p > span > ul: <ul> can't be inside <p>; the browser closes the <p> first"]) }
    end

    context "with one inside a <button> in the <p>" do
      let(:tree) { build { p[button[div]] } }

      it { is_expected.to be_empty }
    end

    context "with phrasing content in the <p>" do
      let(:tree) { build { p[span["a"], em["b"], a(href: "/")["c"]] } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::NestedInteractive do
    let(:rule) { described_class }

    context "with a link in a link" do
      let(:tree) { build { a(href: "/a")[a(href: "/b")] } }

      it { is_expected.to eq(["a > a: <a> can't be inside <a>"]) }
    end

    context "with a button in a link, deeper down" do
      let(:tree) { build { a(href: "/")[span[button["Go"]]] } }

      it { is_expected.to eq(["a > span > button: <button> can't be inside <a>"]) }
    end

    context "with an input in a button" do
      let(:tree) { build { button[input(type: "checkbox")] } }

      it { is_expected.to eq(["button > input: <input> can't be inside <button>"]) }
    end

    context "with a hidden input in another case" do
      let(:tree) { build { button[input(type: "HIDDEN")] } }

      it { is_expected.to be_empty }
    end

    context "with a hidden input or a video without controls" do
      let(:tree) { build { button[input(type: "hidden"), video] } }

      it { is_expected.to be_empty }
    end

    context "with a video with controls" do
      let(:tree) { build { a(href: "/")[video(controls: true)] } }

      it { is_expected.to eq(["a > video: <video> can't be inside <a>"]) }
    end

    context "with a link without href in a button" do
      let(:tree) { build { button[a["Placeholder"]] } }

      it { is_expected.to be_empty }
    end

    context "with a link without href in a link" do
      let(:tree) { build { a(href: "/")[a["Placeholder"]] } }

      it { is_expected.to eq(["a > a: <a> can't be inside <a>"]) }
    end

    context "with an image map in a link" do
      let(:tree) { build { a(href: "/")[img(src: "a.png", alt: "A", usemap: "#m")] } }

      it { is_expected.to eq(["a > img: <img> can't be inside <a>"]) }
    end

    context "with a plain image in a link" do
      let(:tree) { build { a(href: "/")[img(src: "a.png", alt: "A")] } }

      it { is_expected.to be_empty }
    end

    context "with a tabindex in a button" do
      let(:tree) { build { button[span(tabindex: 0)["Go"]] } }

      it { is_expected.to eq(["button > span: <span> with tabindex can't be inside <button>"]) }
    end
  end

  describe Kouyou::Linter::NestedForm do
    let(:rule) { described_class }

    context "with a form in a form" do
      let(:tree) { build { form[div[form]] } }

      it { is_expected.to eq(["form > div > form: <form> can't be inside <form>; the browser ignores the inner one"]) }
    end

    context "with forms side by side" do
      let(:tree) { build { [form, form] } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::ListItemParent do
    let(:rule) { described_class }

    context "with an <li> in a <div>" do
      let(:tree) { build { div[li["a"]] } }

      it { is_expected.to eq(["div > li: <li> must be inside <ul>, <ol> or <menu>, not <div>"]) }
    end

    context "with an <li> in a list, through a component" do
      let(:item) { Class.new { include Kouyou::Component }.new[Kouyou::HTML::Li.new["a"]] }
      let(:tree) do
        child = item
        build { ul[child] }
      end

      it { is_expected.to be_empty }
    end

    context "with an <li> and nothing above it" do
      let(:tree) { build { li["a"] } }

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::TableParts do
    let(:rule) { described_class }

    context "with a <td> in a <table>" do
      let(:tree) { build { table[td["a"]] } }

      it { is_expected.to eq(["table > td: <td> must be inside <tr>, not <table>"]) }
    end

    context "with a <tr> in a <div>" do
      let(:tree) { build { div[tr] } }

      it { is_expected.to eq(["div > tr: <tr> must be inside <table> or <thead> or <tbody> or <tfoot>, not <div>"]) }
    end

    context "with a well-formed table" do
      let(:tree) { build { table[caption["c"], colgroup[col], thead[tr[th["h"]]], tbody[tr[td["d"]]]] } }

      it { is_expected.to be_empty }
    end
  end

  context "with the default rules and valid markup" do
    subject { build { article[h2["Title"], p["Body ", a(href: "/")["link"]], ul[li["a"]]] } }

    it { is_expected.to have_no_lint_offenses }
  end
end
