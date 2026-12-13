# frozen_string_literal: true

module Views
  module Phlex
    # A post in full: the article, its author, comments and the comment form.
    class PostPage < ::Phlex::HTML
      def initialize(post:, fields:, comment_body:)
        @post = post
        @fields = fields
        @comment_body = comment_body
      end

      def view_template
        render Layout.new(title: @post.title, current: "/posts") do
          article(class: "post") do
            header(class: "post-header") do
              h1 { @post.title }
              render Byline.new(author: @post.author, published_on: @post.published_on)
            end
            div(class: "post-body") do
              @post.body.each { |paragraph| p { paragraph } }
              pre { code(class: "language-ruby") { @post.code } }
            end
            render TagList.new(tags: @post.tags)
          end
          render AuthorCard.new(author: @post.author)
          section(class: "comments", "aria-labelledby": "comments-heading") do
            h2(id: "comments-heading") { "#{@post.comments.size} comments" }
            ol(class: "comment-list") { @post.comments.each { |comment| render CommentCard.new(comment: comment) } }
            render CommentForm.new(post: @post, fields: @fields, body: @comment_body)
          end
        end
      end
    end
  end
end
