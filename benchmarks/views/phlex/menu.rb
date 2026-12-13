# frozen_string_literal: true

module Views
  module Phlex
    # A disclosure menu: renders its trigger and items, adding its own
    # attributes to the ones its caller gave.
    class Menu < ::Phlex::HTML
      def initialize(id:, label:, trigger:, items:)
        @id = id
        @label = label
        @trigger = trigger
        @items = items
      end

      def view_template
        div("data-controller": "menu") do
          button(**mix(@trigger, id: "#{@id}-trigger", "aria-controls": @id, "aria-expanded": "false",
                                 "data-action": "menu#toggle")) { @label }
          ul(id: @id, role: "menu", hidden: true) do
            @items.each do |title, href|
              li(role: "none") { a(href: href, role: "menuitem") { title } }
            end
          end
        end
      end
    end
  end
end
