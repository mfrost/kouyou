# frozen_string_literal: true

require_relative "lib/kouyou/version"

Gem::Specification.new do |spec|
  spec.name = "kouyou"
  spec.version = Kouyou::VERSION
  spec.authors = ["Micah Frost"]
  spec.email = ["kouyou@micahfrost.com"]

  spec.summary = "Object-oriented view components that render to HTML."
  spec.description = <<~DESC
    Kouyou (紅葉, autumn leaves) lets you write views as plain Ruby objects.
    Most Ruby view libraries build HTML procedurally, writing it as a template
    runs. Kouyou templates return a tree of objects instead, which can be
    inspected and adjusted before a renderer turns it into HTML.
  DESC
  spec.homepage = "https://github.com/mfrost/kouyou"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://rubydoc.info/gems/kouyou"
  spec.metadata["rubygems_mfa_required"] = "true"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ benchmarks/ examples/ Gemfile .gitignore .rspec spec/ .rubocop.yml mise.toml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "erb", ">= 5.0"
end
