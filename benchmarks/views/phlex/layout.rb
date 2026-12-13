# frozen_string_literal: true

module Views
  module Phlex
    # A full HTML document with the site's header and nav around the page.
    class Layout < ::Phlex::HTML
      NAV = [%w[Posts /posts], %w[Archive /archive], %w[About /about], %w[Admin /admin/posts]].freeze

      def initialize(title:, current:)
        @title = title
        @current = current
      end

      def view_template(&)
        doctype
        html(lang: "en") do
          head do
            meta(charset: "utf-8")
            title { "#{@title} - Autumn Notes" }
            link(rel: "stylesheet", href: "/blog.css")
          end
          body do
            header(class: "site-header") do
              a(href: "/", class: "brand") { "Autumn Notes" }
              nav("aria-label": "Main") { ul { NAV.each { |label, href| nav_item(label, href) } } }
            end
            main(id: "content", &)
            footer(class: "site-footer") { p { "Autumn Notes, 2026" } }
          end
        end
      end

      private

      def nav_item(label, href)
        current = href == @current
        li { a(href: href, class: ("active" if current), "aria-current": ("page" if current)) { label } }
      end
    end
  end
end
