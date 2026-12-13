# frozen_string_literal: true

module Views
  module Kouyou
    # A post in full: the article, its author, comments and the comment form.
    class PostPage
      include ::Kouyou::Component

      alias_component :layout, Layout
      alias_component :byline, Byline
      alias_component :tag_list, TagList
      alias_component :author_card, AuthorCard
      alias_component :comment_card, CommentCard
      alias_component :comment_form, CommentForm

      def initialize(post:, fields:, comment_body:)
        @post = post
        @fields = fields
        @comment_body = comment_body
      end

      def children
        layout(title: @post.title, current: "/posts")[
          article(class: "post")[
            header(class: "post-header")[
              h1[@post.title],
              byline(author: @post.author, published_on: @post.published_on)
            ],
            div(class: "post-body")[
              @post.body.map { |paragraph| p[paragraph] },
              pre[code(class: "language-ruby")[@post.code]]
            ],
            tag_list(tags: @post.tags)
          ],
          author_card(author: @post.author),
          section(class: "comments", "aria-labelledby": "comments-heading")[
            h2(id: "comments-heading")["#{@post.comments.size} comments"],
            ol(class: "comment-list")[@post.comments.map { |comment| comment_card(comment: comment) }],
            comment_form(post: @post, fields: @fields, body: @comment_body)
          ]
        ]
      end
    end
  end
end
