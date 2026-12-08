# frozen_string_literal: true

require "kouyou/rspec"

RSpec.describe "Kouyou::Linter safety rules" do
  subject(:messages) { Kouyou::Linter.new(rules: [rule]).lint(tree).map(&:to_s) }

  let(:builder) { Class.new { include Kouyou::HTML::Elements }.new }

  def build(&) = builder.instance_exec(&)

  describe Kouyou::Linter::SandboxEscape do
    let(:rule) { described_class }

    context "with allow-scripts and allow-same-origin" do
      let(:tree) { build { iframe(src: "/w", sandbox: "allow-forms Allow-Scripts allow-same-origin") } }

      it "reports it" do
        expect(messages).to eq(
          ["iframe: sandbox allows scripts and same-origin, so the frame can remove its own sandbox"]
        )
      end
    end

    context "with only one of them" do
      let(:tree) do
        build { [iframe(sandbox: "allow-scripts"), iframe(sandbox: "allow-same-origin"), iframe(sandbox: true)] }
      end

      it { is_expected.to be_empty }
    end
  end

  describe Kouyou::Linter::TrustedScript do
    let(:rule) { described_class }

    context "with trusted handlers, srcdoc and javascript: URLs" do
      let(:tree) do
        build do
          [button(onclick: safe("go()")), iframe(srcdoc: safe("<p>")), a(href: safe("javascript:void(0)"))]
        end
      end

      it "reports each" do
        expect(messages).to eq(
          [
            "button: onclick runs inline script, which a strict Content Security Policy blocks",
            "iframe: srcdoc runs inline script, which a strict Content Security Policy blocks",
            "a: href runs inline script, which a strict Content Security Policy blocks"
          ]
        )
      end
    end

    context "with trusted values that don't run script" do
      let(:tree) { build { a(href: safe("/x"), title: safe("<b>")) } }

      it { is_expected.to be_empty }
    end

    it "isn't a default rule" do
      expect(Kouyou::Linter::DEFAULT_RULES).not_to include(described_class)
    end
  end
end
