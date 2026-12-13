# frozen_string_literal: true

require "zeitwerk"
require "rails"
require "action_view"
require "view_component"

module Views
  # The blog as ViewComponents, each a class and a sidecar template in
  # view_component/, loaded by Zeitwerk as in an application. They render
  # outside a Rails app, through a bare ActionView context.
  module ViewComponent
    loader = Zeitwerk::Loader.new
    loader.push_dir("#{__dir__}/view_component", namespace: self)
    loader.setup

    def self.view_context = ActionView::Base.empty

    def self.index(**) = view_context.render(PostsIndex.new(**)).to_s

    def self.post(**) = view_context.render(PostPage.new(**)).to_s

    def self.admin(**) = view_context.render(AdminPosts.new(**)).to_s
  end
end
