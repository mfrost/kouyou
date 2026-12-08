# frozen_string_literal: true

module Kouyou
  class Linter
    # An attribute the HTML spec doesn't define for the element. `data-*`,
    # `aria-*`, event handlers and namespaced names (`xml:lang`) are always
    # allowed.
    class UnknownAttribute < Rule
      GLOBAL = %w[
        accesskey autocapitalize autocorrect autofocus class contenteditable dir draggable enterkeyhint
        hidden id inert inputmode is itemid itemprop itemref itemscope itemtype lang nonce popover role
        slot spellcheck style tabindex title translate writingsuggestions
      ].freeze
      FORM_SUBMISSION = %w[formaction formenctype formmethod formnovalidate formtarget].freeze
      ELEMENTS = {
        "a" => %w[href target download ping rel hreflang type referrerpolicy],
        "area" => %w[alt coords shape href target download ping rel referrerpolicy],
        "audio" => %w[src crossorigin preload autoplay loop muted controls],
        "base" => %w[href target],
        "blockquote" => %w[cite],
        "button" => %w[disabled form name popovertarget popovertargetaction type value command commandfor] +
                    FORM_SUBMISSION,
        "canvas" => %w[width height],
        "col" => %w[span], "colgroup" => %w[span],
        "data" => %w[value],
        "del" => %w[cite datetime], "ins" => %w[cite datetime],
        "details" => %w[open name],
        "dialog" => %w[open closedby],
        "embed" => %w[src type width height],
        "fieldset" => %w[disabled form name],
        "form" => %w[accept-charset action autocomplete enctype method name novalidate target rel],
        "html" => %w[xmlns],
        "iframe" => %w[src srcdoc name sandbox allow allowfullscreen width height referrerpolicy loading],
        "img" => %w[alt src srcset sizes crossorigin usemap ismap width height referrerpolicy decoding loading
                    fetchpriority controls],
        "input" => %w[accept alt autocomplete checked dirname disabled form height list max maxlength min minlength
                      multiple name pattern placeholder popovertarget popovertargetaction readonly required size
                      src step type value width] + FORM_SUBMISSION,
        "label" => %w[for],
        "li" => %w[value],
        "link" => %w[href crossorigin rel as media hreflang type referrerpolicy sizes imagesrcset imagesizes
                     integrity blocking color disabled fetchpriority],
        "map" => %w[name],
        "meta" => %w[name http-equiv content charset media],
        "meter" => %w[value min max low high optimum],
        "object" => %w[data type name form width height],
        "ol" => %w[reversed start type],
        "optgroup" => %w[disabled label],
        "option" => %w[disabled label selected value],
        "output" => %w[for form name],
        "progress" => %w[value max],
        "q" => %w[cite],
        "script" => %w[src type nomodule async defer crossorigin integrity referrerpolicy blocking fetchpriority],
        "select" => %w[autocomplete disabled form multiple name required size],
        "slot" => %w[name],
        "source" => %w[type media src srcset sizes width height],
        "style" => %w[media blocking],
        "td" => %w[colspan rowspan headers],
        "template" => %w[shadowrootmode shadowrootdelegatesfocus shadowrootclonable shadowrootserializable],
        "textarea" => %w[autocomplete cols dirname disabled form maxlength minlength name placeholder readonly
                         required rows wrap],
        "th" => %w[colspan rowspan headers scope abbr],
        "time" => %w[datetime],
        "track" => %w[default kind label src srclang],
        "video" => %w[src crossorigin poster preload autoplay playsinline loop muted controls width height]
      }.freeze
      NONE = [].freeze
      private_constant :GLOBAL, :FORM_SUBMISSION, :ELEMENTS, :NONE

      # (see Rule#check)
      def check(element, path)
        element.attributes.filter_map do |attribute|
          next if allowed?(element.tag, attribute.name)

          offense(element, path, "<#{element.tag}> doesn't support the #{attribute.name} attribute")
        end
      end

      private

      def allowed?(tag, name)
        name.data? || name.aria? || name.event_handler? || name.namespaced? ||
          GLOBAL.include?(name) || ELEMENTS.fetch(tag, NONE).include?(name)
      end
    end

    # An enumerated attribute whose value isn't one of its keywords. The
    # browser falls back to the attribute's invalid-value default, which is
    # rarely what was meant. Keywords match ignoring ASCII case, except
    # <ol type>, where "a" and "A" differ.
    class InvalidKeyword < Rule
      REFERRER_POLICIES = %w[
        no-referrer no-referrer-when-downgrade same-origin origin strict-origin origin-when-cross-origin
        strict-origin-when-cross-origin unsafe-url
      ].push("").freeze
      FORM_METHODS = %w[get post dialog].freeze
      ENCODINGS = %w[application/x-www-form-urlencoded multipart/form-data text/plain].freeze

      # On any element that takes the attribute.
      KEYWORDS = {
        "dir" => %w[ltr rtl auto],
        "contenteditable" => ["true", "false", "plaintext-only", ""],
        "draggable" => %w[true false],
        "spellcheck" => ["true", "false", ""],
        "writingsuggestions" => ["true", "false", ""],
        "translate" => ["yes", "no", ""],
        "autocapitalize" => %w[off none on sentences words characters],
        "autocorrect" => ["on", "off", ""],
        "enterkeyhint" => %w[enter done go next previous search send],
        "inputmode" => %w[none text tel url email numeric decimal search],
        "hidden" => ["", "hidden", "until-found"],
        "popover" => ["", "auto", "manual", "hint"],
        "crossorigin" => ["", "anonymous", "use-credentials"],
        "referrerpolicy" => REFERRER_POLICIES,
        "fetchpriority" => %w[high low auto],
        "loading" => %w[lazy eager],
        "decoding" => %w[sync async auto],
        "preload" => ["", "none", "metadata", "auto"],
        "method" => FORM_METHODS, "formmethod" => FORM_METHODS,
        "enctype" => ENCODINGS, "formenctype" => ENCODINGS
      }.freeze

      # Where the keywords depend on the element.
      ELEMENT_KEYWORDS = {
        "button" => { "type" => %w[submit reset button] },
        "input" => {
          "type" => %w[
            hidden text search tel url email password date month week time datetime-local number range color
            checkbox radio file submit image reset button
          ]
        },
        "ol" => { "type" => %w[1 a A i I] },
        "form" => { "autocomplete" => %w[on off] },
        "track" => { "kind" => %w[subtitles captions descriptions chapters metadata] },
        "textarea" => { "wrap" => %w[soft hard] },
        "th" => { "scope" => %w[row col rowgroup colgroup] },
        "area" => { "shape" => %w[rect circle poly default] }
      }.freeze
      CASE_SENSITIVE = [%w[ol type]].freeze
      NONE = {}.freeze
      private_constant :REFERRER_POLICIES, :FORM_METHODS, :ENCODINGS, :KEYWORDS, :ELEMENT_KEYWORDS, :CASE_SENSITIVE,
                       :NONE

      # (see Rule#check)
      def check(element, path)
        enumerated = KEYWORDS.merge(ELEMENT_KEYWORDS.fetch(element.tag, NONE))
        element.attributes.filter_map do |attribute|
          name, keywords = enumerated.find { |enumerated_name, _| attribute.name == enumerated_name }
          next unless keywords

          next if valid?(element.tag, name, attribute.value, keywords)

          shown = keywords.map { |keyword| keyword.empty? ? '""' : keyword }.join(", ")
          offense(element, path, %(#{attribute.name}="#{attribute.value}" isn't one of: #{shown}))
        end
      end

      private

      def valid?(tag, name, value, keywords)
        return keywords.include?(value) if CASE_SENSITIVE.include?([tag, name])

        value.keyword?(*keywords)
      end
    end

    # The rules for attributes the HTML spec doesn't allow.
    ATTRIBUTES = [UnknownAttribute, InvalidKeyword].freeze
  end
end
