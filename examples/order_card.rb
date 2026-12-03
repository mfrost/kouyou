# frozen_string_literal: true

# An order card with an actions menu, composed from two general components.
#
#   ruby -Ilib examples/order_card.rb

require "kouyou"

# A titled card. Its content goes in the body, and the footer is a named slot.
class Card
  include Kouyou::Component

  def initialize(title:, footer: nil)
    @title = title
    @footer = footer
  end

  def children
    article(class: "card")[
      header(class: "card-header")[h2[@title]],
      div(class: "card-body")[content],
      (footer(class: "card-footer")[@footer] if @footer)
    ]
  end
end

# A disclosure menu. It wires the trigger and items its caller built, adding ids,
# ARIA roles and its own data-action to theirs.
class Menu
  include Kouyou::Component

  def initialize(id:, trigger:, items:)
    @id = id
    @trigger = trigger
    @items = items
  end

  def children
    div("data-controller": "menu")[
      wire(@trigger, id: "#{@id}-trigger", "aria-controls": @id, "aria-expanded": false, "data-action": "menu#toggle"),
      ul(id: @id, role: "menu", hidden: true)[
        @items.map { |item| li(role: "none")[wire(item, role: "menuitem")] }
      ]
    ]
  end

  private

  # Triggers and items take attributes through attributes/attributes=, as elements do.
  def wire(node, **attributes)
    node.attributes = node.attributes.merge(attributes)
    node
  end
end

# A Card and a Menu for one order, under names of this template's choosing.
class OrderCard
  include Kouyou::Component

  alias_component :card, Card
  alias_component :dropdown, Menu

  def initialize(order) = @order = order

  def children
    card(title: "Order #{@order[:number]}", footer: a(href: "/orders/#{@order[:id]}")["View order"])[
      p(class: "total")["Total: ", @order[:total]],
      dropdown(
        id: "order-#{@order[:id]}-actions",
        trigger: button(type: "button", class: "btn", "data-action": "analytics#track")["Actions"],
        items: [
          a(href: "/orders/#{@order[:id]}/edit")["Edit"],
          a(href: "/orders/#{@order[:id]}/refund")["Refund"]
        ]
      )
    ]
  end
end

puts OrderCard.new({ id: 7, number: "A-1007", total: "$42.00" }).to_html

# Prints (line breaks added):
#
#   <article class="card">
#   <header class="card-header"><h2>Order A-1007</h2></header>
#   <div class="card-body"><p class="total">Total: $42.00</p>
#   <div data-controller="menu">
#   <button type="button" class="btn" data-action="analytics#track menu#toggle" id="order-7-actions-trigger" aria-controls="order-7-actions" aria-expanded="false">Actions</button>
#   <ul id="order-7-actions" role="menu" hidden>
#   <li role="none"><a href="/orders/7/edit" role="menuitem">Edit</a></li>
#   <li role="none"><a href="/orders/7/refund" role="menuitem">Refund</a></li>
#   </ul></div></div>
#   <footer class="card-footer"><a href="/orders/7">View order</a></footer>
#   </article>
