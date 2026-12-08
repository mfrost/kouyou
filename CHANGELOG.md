# Changelog

## Unreleased

- `Attribute#name` is an `Attribute::Name`, which renders as written and
  compares ignoring ASCII case, as the DOM does. `Attributes` finds, merges and
  compares attributes by it, so `class` and `CLASS` are one attribute.

## 0.1.0 - 2026-12-03

Initial release: elements and components, component aliases, attribute
merging for wiring a child, and an HTML renderer.
