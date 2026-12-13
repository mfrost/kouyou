# frozen_string_literal: true

require "date"

# The blog's records. Titles, bodies and comments carry `<`, `>` and `&`, so
# every page exercises escaping.
module Benchmarks
  Author = Data.define(:name, :handle, :bio, :avatar_url)
  Tag = Data.define(:name, :slug)
  Comment = Data.define(:id, :author_name, :posted_on, :body)
  Action = Data.define(:title, :path)
  Post = Data.define(:id, :slug, :title, :author, :status, :published_on, :excerpt, :body, :code, :tags, :comments,
                     :actions)
  Field = Data.define(:name, :label, :type, :value, :hint, :error, :required)

  AUTHORS = [
    Author.new(name: "Lorem Ipsum", handle: "lorem", bio: "Lorem ipsum dolor & sit amet.",
               avatar_url: "/avatars/lorem.png"),
    Author.new(name: "Dolor Sit", handle: "dolor", bio: "Consectetur <adipiscing> elit.",
               avatar_url: "/avatars/dolor.png"),
    Author.new(name: "Amet Consectetur", handle: "amet", bio: "Sed do eiusmod tempor, incididunt ut labore.",
               avatar_url: "/avatars/amet.png")
  ].freeze

  TAGS = %w[ruby html accessibility performance testing design].map { |name| Tag.new(name: name, slug: name) }.freeze

  STATUSES = %w[published draft scheduled archived].freeze

  COMMENTS = Array.new(40) do |i|
    Comment.new(
      id: 500 + i,
      author_name: "Reader #{i}",
      posted_on: Date.new(2026, 11, 1) + i,
      body: "Comment #{i}: ut enim ad <minim> & veniam, quis nostrud."
    )
  end.freeze

  BODY = Array.new(8) { |i| "Paragraph #{i + 1}: lorem ipsum dolor sit & amet, it's <consectetur> elit." }.freeze

  CODE = <<~RUBY
    def children
      article[h2[@title], content]
    end
  RUBY

  POSTS = Array.new(200) do |i|
    id = 1000 + i
    slug = "lorem-ipsum-#{id}"
    Post.new(
      id: id,
      slug: slug,
      title: "Lorem ipsum <dolor> & sit amet, part #{i + 1}",
      author: AUTHORS[i % AUTHORS.size],
      status: STATUSES[i % STATUSES.size],
      published_on: Date.new(2026, 1, 1) + i,
      excerpt: "Part #{i + 1}: sed do eiusmod tempor & incididunt ut <labore> et dolore.",
      body: BODY,
      code: CODE,
      tags: TAGS.rotate(i).first((i % 3) + 1),
      comments: COMMENTS.first(i % COMMENTS.size),
      actions: [
        Action.new(title: "Edit", path: "/admin/posts/#{id}/edit"),
        Action.new(title: "Preview", path: "/posts/#{slug}"),
        Action.new(title: "Delete", path: "/admin/posts/#{id}/delete")
      ].freeze
    )
  end.freeze

  COMMENT_FIELDS = [
    Field.new(name: "name", label: "Name", type: "text", value: nil, hint: nil, error: "Name can't be blank",
              required: true),
    Field.new(name: "email", label: "Email", type: "email", value: "reader@example.com",
              hint: "Never shown publicly", error: nil, required: true),
    Field.new(name: "website", label: "Website", type: "url", value: "https://example.com/?a=1&b=<2>",
              hint: nil, error: nil, required: false)
  ].freeze
end
