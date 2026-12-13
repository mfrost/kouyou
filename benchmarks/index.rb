# frozen_string_literal: true

require_relative "setup"

Benchmarks.ips(:index, :long_index)
