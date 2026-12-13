# frozen_string_literal: true

module Views
  module Kouyou
    # A disclosure menu that wires the trigger and items its caller built.
    class Menu
      include ::Kouyou::Component

      def initialize(id:, trigger:, items:)
        @id = id
        @trigger = trigger
        @items = items
      end

      def children
        div("data-controller": "menu")[
          wire(@trigger, id: "#{@id}-trigger", "aria-controls": @id, "aria-expanded": false,
                         "data-action": "menu#toggle"),
          ul(id: @id, role: "menu", hidden: true)[
            @items.map { |item| li(role: "none")[wire(item, role: "menuitem")] }
          ]
        ]
      end

      private

      def wire(node, **attributes)
        node.attributes = node.attributes.merge(attributes)
        node
      end
    end
  end
end
