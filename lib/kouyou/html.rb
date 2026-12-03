# frozen_string_literal: true

module Kouyou
  # One Element subclass per HTML tag (HTML::Div, HTML::H1, HTML::Template),
  # so a tree can be matched by class and a tag subclassed with defaults.
  #
  # Tags such as object, data, time and map become HTML::Object, HTML::Data
  # and so on, which shadow the top-level constants inside this namespace:
  # refer to those with a leading `::` here.
  module HTML
    # @return [Array<String>] tags of elements that take children
    STANDARD_TAGS = %w[
      a abbr address article aside audio b bdi bdo blockquote body button
      canvas caption cite code colgroup data datalist dd del details dfn
      dialog div dl dt em fieldset figcaption figure footer form h1 h2 h3 h4
      h5 h6 head header hgroup html i iframe ins kbd label legend li main map
      mark menu meter nav noscript object ol optgroup option output p picture
      pre progress q rp rt ruby s samp script search section select slot
      small span strong style sub summary sup table tbody td template textarea
      tfoot th thead time title tr u ul var video
    ].freeze

    # @return [Array<String>] tags of elements that can't have children
    VOID_TAGS = %w[area base br col embed hr img input link meta source track wbr].freeze

    # @return [Hash{String => Class}] element classes by tag name
    TAGS = { Element => STANDARD_TAGS, VoidElement => VOID_TAGS }.flat_map do |superclass, tags|
      tags.map do |tag|
        element_class = ::Class.new(superclass)
        # Evaluated source doesn't inherit this file's magic comment; with its
        # own, `tag` returns one frozen literal instead of a new string per call.
        element_class.class_eval <<~RUBY, __FILE__, __LINE__ + 1
          # frozen_string_literal: true

          def tag = #{tag.inspect} # def tag = "div"
        RUBY
        [tag, const_set(tag.capitalize, element_class)]
      end
    end.to_h.freeze
  end
end
