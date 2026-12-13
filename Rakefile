# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"

RSpec::Core::RakeTask.new(:spec)

require "rubocop/rake_task"

RuboCop::RakeTask.new

desc "Lint the YARD docs"
task :yard_lint do
  sh "yard-lint", "--no-progress", "lib"
end

desc "Run the benchmarks in benchmarks/"
task :bench do
  Bundler.with_unbundled_env do
    Dir["benchmarks/*.rb"].each do |script|
      next if %w[setup.rb data.rb].include?(File.basename(script))

      sh "ruby", script
    end
  end
end

desc "Run the checks CI runs"
task ci: %i[spec rubocop yard_lint]

task default: :ci
