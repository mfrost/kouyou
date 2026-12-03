# frozen_string_literal: true

# Components shared by several specs.
module Fixtures
  # Places the content it's given below its title.
  class Card
    include Kouyou::Component

    def initialize(title:)
      @title = title
    end

    def children
      article(class: "card")[
        h2[@title],
        content
      ]
    end
  end

  # A component that can be wired: it takes attributes from a parent through
  # `attributes`/`attributes=`, as elements do, and puts them on its root.
  class Button
    include Kouyou::Component

    DEFAULTS = Kouyou::Attributes.new(type: "button", class: "btn")

    attr_reader :attributes

    def initialize(label)
      @label = label
      @attributes = Kouyou::Attributes.new({})
    end

    def attributes=(attributes)
      @attributes = Kouyou::Attributes.from(attributes)
    end

    def children = button(DEFAULTS.merge(attributes))[@label]
  end

  # Wired the same way as Button.
  class Link
    include Kouyou::Component

    attr_reader :attributes

    def initialize(label, href:)
      @label = label
      @href = href
      @attributes = Kouyou::Attributes.new({})
    end

    def attributes=(attributes)
      @attributes = Kouyou::Attributes.from(attributes)
    end

    def children = a(Kouyou::Attributes.new(href: @href, class: "link").merge(attributes))[@label]
  end

  # Adds the attributes a menu needs to the trigger and items it's given.
  # Button and Link know nothing about menus.
  class Menu
    include Kouyou::Component

    def initialize(trigger:, items:, id:)
      @trigger = trigger
      @items = items
      @id = id
    end

    def children
      div("data-controller": "menu")[
        wire(
          @trigger,
          id: "#{@id}-trigger",
          "aria-haspopup": "menu",
          "aria-expanded": false,
          "aria-controls": @id,
          "data-action": "menu#toggle",
          "data-menu-target": "trigger"
        ),
        ul(id: @id, role: "menu", "aria-labelledby": "#{@id}-trigger", hidden: true)[
          @items.map do |item|
            li(role: "none")[wire(item, role: "menuitem", tabindex: "-1", "data-menu-target": "item")]
          end
        ]
      ]
    end

    private

    # Menu's contract with its trigger and items: they take attributes
    # through `attributes` and `attributes=`. What each does with them is up
    # to it.
    def wire(node, **attributes)
      node.attributes = node.attributes.merge(attributes)
      node
    end
  end
end
