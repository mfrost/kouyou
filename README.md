# Kouyou

Kouyou (紅葉, "autumn leaves") lets you write HTML views as plain Ruby
objects. A component's `children` is an expression that builds a tree of
elements and components. A renderer turns that tree into HTML.

```ruby
class Card
  include Kouyou::Component

  def initialize(title:) = @title = title

  def children
    article(class: "card")[h2[@title], content]
  end
end

Card.new(title: "Autumn")["Leaves <fall> & turn red"].to_html
# => <article class="card"><h2>Autumn</h2>Leaves &lt;fall&gt; &amp; turn red</article>
```

Check out the [documentation](https://rubydoc.info/gems/kouyou) or see more [examples](examples/) here.

## Object Oriented Components

Most view libraries are procedural, building a view buffer as they go. Building
a tree first allows:

- **A parent can send messages a child it was given** before anything is written.
  A menu can add `id`, `aria-*` and `data-*` attributes to the trigger button
  its caller passed in, and the button knows nothing about menus.
- **Renderers are separate from templates.** Nodes know nothing about HTML
  output, so other renderers need no change to them.
- **Trees can be inspected and compared**: elements have structural `==`, as
  the DOM's `isEqualNode`, and every element is an instance of its own class
  (`Kouyou::HTML::Div`).

## Contributing 

Everyone interacting in the Kouyou project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](CODE_OF_CONDUCT.md).

```bash
bin/setup
bundle exec rspec
bundle exec rubocop
bundle exec yard stats --list-undoc
```

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
