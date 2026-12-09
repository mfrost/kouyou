# frozen_string_literal: true

require_relative "kouyou/version"

# Ruby components that build an in-memory tree, rendered to HTML afterwards.
module Kouyou
  # Included by every Kouyou error: `rescue Kouyou::Error` catches them all.
  module Error; end

  # Still an ::ArgumentError, so existing rescues keep working.
  class ArgumentError < ::ArgumentError
    include Error
  end

  # Raised when a component can't be built, such as when it has no single root.
  class BuildError < StandardError
    include Error
  end

  # Markup trusted as is: renderers emit it without escaping. It is a node
  # like any other, so it can sit anywhere in the tree.
  #
  # It follows Rails' `html_safe?` convention, so Rails writes it unescaped
  # too: `SafeBuffer` checks `html_safe?`, then appends it through `to_str`.
  class SafeString
    # @return [String] the markup, frozen
    attr_reader :to_s

    # @param string [#to_s] the markup; it is copied, so later changes to the
    #   original don't reach the tree
    def initialize(string)
      @to_s = string.to_s.dup.freeze
      freeze
    end

    alias to_str to_s

    # @return [true]
    def html_safe? = true
  end
end

require_relative "kouyou/attribute"
require_relative "kouyou/attributes"
require_relative "kouyou/node"
require_relative "kouyou/element"
require_relative "kouyou/html"
require_relative "kouyou/html/elements"
require_relative "kouyou/component_aliases"
require_relative "kouyou/component"
require_relative "kouyou/renderer/html"
require_relative "kouyou/renderer/text"
