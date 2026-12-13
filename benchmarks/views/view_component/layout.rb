# frozen_string_literal: true

module Views
  module ViewComponent
    # A full HTML document with the site's header and nav around the page.
    class Layout < ::ViewComponent::Base
      NAV = [%w[Posts /posts], %w[Archive /archive], %w[About /about], %w[Admin /admin/posts]].freeze

      def initialize(title:, current:)
        @title = title
        @current = current
      end
    end
  end
end
