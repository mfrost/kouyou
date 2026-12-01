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
end
