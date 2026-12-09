# Changelog

## Unreleased

- `Attribute#name` is an `Attribute::Name`, which renders as written and
  compares ignoring ASCII case, as the DOM does. `Attributes` finds, merges and
  compares attributes by it, so `class` and `CLASS` are one attribute.
- `Attribute#value` is an `Attribute::Value`, with `keyword?` and `tokens`
  that follow HTML's matching rules. A bare attribute's value is `bare?` and
  equals `""`; `merge` yields Values to its block. `Attributes#to_h` still
  returns Strings and `true`.
- `Attributes#fetch` returns an omitted attribute for a missing name.
- `Attribute#javascript?` is true for a `javascript:` URL, which is only kept
  when trusted.
- `Node#text_content` returns a tree's text without tags, like the DOM's
  `textContent`. It uses the new `Renderer::Text`.

## 0.1.0 - 2026-12-03

Initial release: elements and components, component aliases, attribute
merging for wiring a child, and an HTML renderer.
