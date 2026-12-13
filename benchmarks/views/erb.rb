# frozen_string_literal: true

require "erb"

module Views
  # The blog as plain ERB templates, one per file in erb/, compiled to methods:
  # the baseline, with no component layer. Each template declares its
  # arguments in a Rails-style `locals:` comment, a partial is a method that
  # returns a String, and the layout wraps a page as a Rails controller would.
  module ERB
    extend ::ERB::Util

    Dir["#{__dir__}/erb/*.html.erb"].each do |path|
      source = File.read(path)
      locals = source[/\A<%# locals: \((.*)\) -%>/, 1] or raise "#{path} declares no locals"
      name = File.basename(path, ".html.erb")
      ::ERB.new(source, trim_mode: "-").def_method(singleton_class, "#{name}(#{locals})", path)
    end

    def self.index(**) = layout(title: "Posts", current: "/posts") { posts_index(**) }

    def self.post(post:, **) = layout(title: post.title, current: "/posts") { post_page(post:, **) }

    def self.admin(**) = layout(title: "Posts", current: "/admin/posts") { admin_posts(**) }
  end
end
