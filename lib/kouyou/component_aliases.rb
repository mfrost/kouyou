# frozen_string_literal: true

module Kouyou
  # Short names for components in templates. Every {Component} class has
  # `alias_component`; a module can extend this to share a set of aliases
  # with the classes that include it.
  #
  # @example
  #   class OrderPage
  #     include Kouyou::Component
  #
  #     alias_component :card, UI::Card
  #
  #     def children = card(title: "Order")[p["Total"]]
  #   end
  #
  # @example Sharing aliases
  #   module UI::Aliases
  #     extend Kouyou::ComponentAliases
  #
  #     alias_component :card, UI::Card
  #   end
  module ComponentAliases
    # Defines a private method `name` that builds `component` with the
    # arguments it's given: `card(title: "Hi")` is `UI::Card.new(title: "Hi")`.
    # The method is this class's or module's own, so only its templates have
    # it, and like any of its own methods it wins over an element of the same
    # name (see {HTML::Elements}).
    #
    # @param name [Symbol, String]
    # @param component [Class]
    # @return [Symbol] the name
    def alias_component(name, component)
      define_method(name) { |*args, **options, &block| component.new(*args, **options, &block) }
      private name
      name.to_sym
    end
  end
end
