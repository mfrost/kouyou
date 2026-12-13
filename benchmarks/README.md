# Benchmarks

Kouyou compared with [Phlex](https://www.phlex.fun),
[ViewComponent](https://viewcomponent.org) and plain ERB, rendering the same
blog in each.

## Running

They have their own Gemfile, so the other libraries stay out of Kouyou's
development bundle:

```sh
BUNDLE_GEMFILE=benchmarks/Gemfile bundle install
bundle exec rake bench               # all of them
ruby benchmarks/post.rb              # one
RUBYOPT=--yjit bundle exec rake bench
ruby benchmarks/setup.rb             # only check every library renders the same HTML
```

Results vary by machine and Ruby version, so give both when quoting numbers,
and whether YJIT was on. Each script prints them in its header.
