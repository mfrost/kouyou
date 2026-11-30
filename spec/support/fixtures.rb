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
end
