# frozen_string_literal: true

# Loads every library's views and the blog's data, and checks the libraries
# render the same HTML before anything is timed.

ENV["BUNDLE_GEMFILE"] = File.expand_path("Gemfile", __dir__)
require "bundler/setup"

require "benchmark/ips"

require_relative "data"
require_relative "views/kouyou"
require_relative "views/phlex"
require_relative "views/erb"
require_relative "views/view_component"

# The libraries compared, the pages rendered, and checks shared by the scripts.
module Benchmarks
  LIBRARIES = {
    "kouyou" => Views::Kouyou,
    "phlex" => Views::Phlex,
    "erb" => Views::ERB,
    "view_component" => Views::ViewComponent
  }.freeze

  # A page to render: the views method that renders it, and its arguments.
  Scenario = Data.define(:description, :view, :args) do
    def render(views) = views.public_send(view, **args)
  end

  SCENARIOS = {
    index: Scenario.new("The front page: 20 post summaries and pagination", :index,
                        { posts: POSTS.first(20), page: 1, total_pages: 10 }),
    long_index: Scenario.new("The front page with 200 post summaries", :index,
                             { posts: POSTS, page: 1, total_pages: 10 }),
    post: Scenario.new("A post: 8 paragraphs, 40 comments and a comment form with errors", :post,
                       { post: POSTS.first.with(comments: COMMENTS), fields: COMMENT_FIELDS,
                         comment_body: "Duis aute irure & dolor's <reprehenderit>" }),
    admin: Scenario.new("The admin's posts table: 50 rows with a status and a menu each", :admin,
                        { posts: POSTS.first(50) })
  }.freeze

  # Whitespace between tags differs with each library's template style, and
  # isn't what's being compared. Phlex leaves `&` unescaped in attribute
  # values; where a space follows it, browsers read it back the same.
  def self.normalize(html) = html.gsub(/>\s+</, "><").gsub("&amp;", "&").strip

  def self.verify(name, scenario)
    outputs = LIBRARIES.transform_values { |views| normalize(scenario.render(views)) }
    expected = outputs.fetch("kouyou")
    outputs.each do |library, html|
      next if html == expected

      at = (0...[html.size, expected.size].min).find { |i| html[i] != expected[i] }
      excerpt = ->(text) { text[[at - 80, 0].max, 200] }
      abort "#{library} renders #{name} differently from kouyou, at #{at}:\n" \
            "#{library}: #{excerpt.call(html)}\nkouyou: #{excerpt.call(expected)}"
    end
  end

  def self.header(title)
    yjit = defined?(RubyVM::YJIT) && RubyVM::YJIT.enabled? ? "YJIT" : "no JIT"
    puts "== #{title} (#{RUBY_DESCRIPTION}, #{yjit})"
  end

  # Renders per second for each library, compared.
  def self.ips(*names)
    names.each do |name|
      scenario = SCENARIOS.fetch(name)
      header("#{scenario.description}: renders per second")
      Benchmark.ips do |x|
        LIBRARIES.each { |library, views| x.report(library) { scenario.render(views) } }
        x.compare!
      end
    end
  end

  SCENARIOS.each { |name, scenario| verify(name, scenario) }
end
