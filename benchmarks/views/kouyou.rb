# frozen_string_literal: true

require "zeitwerk"
require "kouyou"

module Views
  # The blog as Kouyou components, one per file in kouyou/, loaded by Zeitwerk as
  # in an application.
  module Kouyou
    loader = Zeitwerk::Loader.new
    loader.push_dir("#{__dir__}/kouyou", namespace: self)
    loader.setup

    def self.index(**) = PostsIndex.new(**).to_html

    def self.post(**) = PostPage.new(**).to_html

    def self.admin(**) = AdminPosts.new(**).to_html
  end
end
