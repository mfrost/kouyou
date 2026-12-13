# frozen_string_literal: true

module Views
  module Kouyou
    # A full HTML document with the site's header and nav around the page.
    class Layout
      include ::Kouyou::Component

      NAV = [%w[Posts /posts], %w[Archive /archive], %w[About /about], %w[Admin /admin/posts]].freeze

      def initialize(title:, current:)
        @title = title
        @current = current
      end

      def children
        [
          doctype,
          html(lang: "en")[
            head[meta(charset: "utf-8"), title["#{@title} - Autumn Notes"], link(rel: "stylesheet", href: "/blog.css")],
            body[
              header(class: "site-header")[
                a(href: "/", class: "brand")["Autumn Notes"],
                nav("aria-label": "Main")[ul[NAV.map { |label, href| nav_item(label, href) }]]
              ],
              main(id: "content")[content],
              footer(class: "site-footer")[p["Autumn Notes, 2026"]]
            ]
          ]
        ]
      end

      private

      def nav_item(label, href)
        current = href == @current
        li[a(href: href, class: ("active" if current), "aria-current": ("page" if current))[label]]
      end
    end
  end
end
