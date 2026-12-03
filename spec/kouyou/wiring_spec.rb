# frozen_string_literal: true

# Wiring belongs to the app: a parent adds attributes to a child it was given
# through whatever the child offers. These specs are the design case.
RSpec.describe "Wiring a child component" do
  subject(:menu) { Fixtures::Menu.new(id: "actions", trigger: trigger, items: items) }

  let(:trigger) { Fixtures::Button.new("Options") }
  let(:items) { [Fixtures::Link.new("Edit", href: "/edit"), Fixtures::Link.new("Delete", href: "/delete")] }

  it "lets a menu wire its trigger and items" do
    expect(menu.to_html).to eq(
      '<div data-controller="menu">' \
      '<button type="button" class="btn" id="actions-trigger" aria-haspopup="menu" aria-expanded="false" ' \
      'aria-controls="actions" data-action="menu#toggle" data-menu-target="trigger">Options</button>' \
      '<ul id="actions" role="menu" aria-labelledby="actions-trigger" hidden>' \
      '<li role="none"><a href="/edit" class="link" role="menuitem" tabindex="-1" ' \
      'data-menu-target="item">Edit</a></li>' \
      '<li role="none"><a href="/delete" class="link" role="menuitem" tabindex="-1" ' \
      'data-menu-target="item">Delete</a></li>' \
      "</ul></div>"
    )
  end

  it "keeps the caller's instances in the tree" do
    expect(menu.root.children.first).to be(trigger)
  end

  it "renders the same HTML each time" do
    expect(menu.to_html).to eq(menu.to_html)
  end

  context "with an element as the trigger" do
    let(:trigger) { Kouyou::HTML::Button.new(type: "button")["Options"] }
    let(:items) { [] }

    it "wires it the same way" do
      expect(menu.to_html).to start_with(
        '<div data-controller="menu"><button type="button" id="actions-trigger" aria-haspopup="menu"'
      )
    end
  end

  context "with a trigger that has its own actions" do
    let(:trigger) { Fixtures::Button.new("Options").tap { |button| button.attributes = { "data-action": "x#y" } } }
    let(:items) { [] }

    it "combines them with the menu's" do
      expect(menu.to_html).to include('data-action="x#y menu#toggle"')
    end
  end

  context "with a trigger's own attributes" do
    it "keeps them" do
      trigger.attributes = { class: "wide" }

      expect(trigger.to_html).to eq('<button type="button" class="btn wide">Options</button>')
    end
  end
end
