# frozen_string_literal: true

require "zeitwerk"
require "phlex"

module Views
  # The blog as Phlex components, one per file in phlex/, loaded by Zeitwerk as
  # in an application.
  #
  # Phlex caches the HTML for each set of attributes, within a budget that
  # grows with the size of the component files loaded. So its results depend
  # on how much view code is loaded, and on how many distinct attribute values
  # a page has: rows with their own `id` and `href` miss once the budget is
  # full.
  module Phlex
    loader = Zeitwerk::Loader.new
    loader.push_dir("#{__dir__}/phlex", namespace: self)
    loader.setup

    def self.index(**) = PostsIndex.new(**).call

    def self.post(**) = PostPage.new(**).call

    def self.admin(**) = AdminPosts.new(**).call
  end
end
