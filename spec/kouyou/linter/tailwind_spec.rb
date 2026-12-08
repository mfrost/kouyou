# frozen_string_literal: true

require "kouyou/linter/tailwind"

RSpec.describe Kouyou::Linter::TailwindConflicts do
  subject(:messages) { Kouyou::Linter.new(rules: [described_class]).lint(Kouyou::HTML::Div.new(class: classes)) }

  def self.conflicts(classes, group)
    context "with #{classes}" do
      let(:classes) { classes }

      it "reports #{group}" do
        expect(messages.map(&:message)).to eq(
          ["#{classes.split.join(" and ")} both set #{group}; " \
           "which applies depends on the stylesheet, not the order here"]
        )
      end
    end
  end

  def self.fine(classes, why)
    context "with #{classes}" do
      let(:classes) { classes }

      it("reports nothing: #{why}") { expect(messages).to be_empty }
    end
  end

  conflicts "p-2 p-4", "padding"
  conflicts "flex block", "display"
  conflicts "text-left text-center", "text-align"
  conflicts "text-sm text-lg", "font-size"
  conflicts "text-red-500 text-blue-500/50", "color"
  conflicts "bg-white bg-[#fafafa]", "background-color"
  conflicts "w-4 w-[10px]", "width"
  conflicts "md:p-2 md:p-4", "padding"
  conflicts "-mt-2 mt-4", "margin-top"
  conflicts "rounded rounded-lg", "border-radius"
  conflicts "rounded-t rounded-t-lg", "border-radius-t"
  conflicts "rounded-br-md rounded-br-none", "border-radius-br"
  conflicts "pl-2 pl-4", "padding-left"
  conflicts "border-x-2 border-x-4", "border-width-x"
  conflicts "border border-2", "border-width"
  conflicts "shadow-sm shadow-lg", "box-shadow"
  conflicts "text-lg text-[14px]", "font-size"

  fine "p-4 px-2", "an axis refines the shorthand"
  fine "p-2 md:p-4", "the variants differ"
  fine "hover:p-2 focus:p-4", "the variants differ"
  fine "p-2 p-4!", "the important one wins"
  fine "text-sm text-red-500 text-center", "size, color and alignment are different properties"
  fine "text-lg text-[#333]", "an arbitrary color isn't a size"
  fine "border border-red-500 border-dashed", "width, color and style are different properties"
  fine "rounded-lg rounded-t-none", "a corner refines the radius"
  fine "pt-2 pb-4 pl-1", "each side is its own property"
  fine "shadow-lg shadow-black", "size and color are different properties"
  fine "card btn btn-primary", "unknown classes are left alone"
  fine "[mask-type:luminance] [&:hover]:p-2", "brackets can hold colons"

  context "when wiring merges a conflicting class" do
    subject(:messages) do
      child = Kouyou::HTML::Button.new(class: "btn p-2")
      child.attributes = child.attributes.merge(class: "p-4")
      Kouyou::Linter.new(rules: [described_class]).lint(child).map(&:to_s)
    end

    it "reports it" do
      expect(messages).to eq(
        ["button: p-2 and p-4 both set padding; which applies depends on the stylesheet, not the order here"]
      )
    end
  end
end
