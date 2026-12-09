# frozen_string_literal: true

RSpec.describe Kouyou::Attribute do
  subject(:attribute) { described_class.new(name, given) }

  let(:name) { :title }
  let(:given) { "Hi" }

  describe ".new" do
    it { is_expected.to be_frozen }

    context "with an unsafe name" do
      let(:name) { "x onload" }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, 'unsafe attribute name: "x onload"')
      end
    end

    context "with a name that isn't a String or Symbol" do
      let(:name) { 1 }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, /must be Strings or Symbols, got 1/)
      end
    end

    context "with a Hash value" do
      let(:name) { :data }
      let(:given) { { id: 1 } }

      it "raises Kouyou::ArgumentError" do
        expect { attribute }.to raise_error(Kouyou::ArgumentError, /data can't take a Hash: write each/)
      end
    end
  end

  describe ".new for script" do
    let(:safe_buffer) { Class.new(String) { def html_safe? = true } }

    {
      "an event handler" => [:onclick, "go()"],
      "an event handler in another case" => ["OnClick", "go()"],
      "an event handler with other characters" => [:on_click, "go()"],
      "true for an event handler" => [:onclick, true],
      "srcdoc" => [:srcdoc, "<p>Hi</p>"]
    }.each do |description, (attribute_name, attribute_value)|
      context "with #{description}" do
        let(:name) { attribute_name }
        let(:given) { attribute_value }

        it "raises Kouyou::ArgumentError" do
          expect { attribute }
            .to raise_error(Kouyou::ArgumentError, /"#{attribute_name}" runs its value as script/)
        end
      end
    end

    context "with a SafeString" do
      let(:name) { :onclick }
      let(:given) { Kouyou::SafeString.new("history.back()") }

      it("keeps it") { expect(attribute.value).to eq("history.back()") }
    end

    context "with an html_safe? String" do
      let(:name) { :srcdoc }
      let(:given) { safe_buffer.new("<p>Hi</p>") }

      it("keeps it") { expect(attribute.value).to eq("<p>Hi</p>") }
    end

    context "with nil" do
      let(:name) { :onclick }
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end
  end

  describe "#name" do
    subject { attribute.name }

    context "with a Symbol" do
      let(:name) { :"aria-label" }

      it("is its name") { is_expected.to eq("aria-label") }
    end

    context "with a String" do
      let(:name) { "data-menu_target" }

      it("is the String as given") { is_expected.to eq("data-menu_target") }
    end
  end

  describe "#value" do
    subject(:value) { attribute.value }

    context "with text" do
      it("keeps it") { is_expected.to eq("Hi") }
    end

    context "with a Symbol" do
      let(:given) { :_blank }

      it("is its name") { is_expected.to eq("_blank") }
    end

    context "with a number" do
      let(:given) { 1 }

      it("is it as text") { is_expected.to eq("1") }
    end

    context "with an Array" do
      let(:given) { ["card", nil, false, [:card__title, "wide"]] }

      it("joins a token list") { is_expected.to eq("card card__title wide") }
    end

    context "with nil" do
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end

    context "with a boolean attribute" do
      let(:name) { :hidden }

      context "when true" do
        let(:given) { true }

        it { is_expected.to be_bare }
      end

      context "when false" do
        let(:given) { false }

        it { is_expected.to be_omitted }
      end
    end

    context "with a true/false attribute" do
      %w[contenteditable draggable spellcheck writingsuggestions].each do |attribute_name|
        context "named #{attribute_name}" do
          let(:name) { attribute_name }

          context "when true" do
            let(:given) { true }

            it("is \"true\"") { is_expected.to eq("true") }
          end

          context "when false" do
            let(:given) { false }

            it("is \"false\"") { is_expected.to eq("false") }
          end
        end
      end
    end

    context "with an aria-* attribute" do
      let(:name) { :"aria-expanded" }

      context "when true" do
        let(:given) { true }

        it("is \"true\"") { is_expected.to eq("true") }
      end

      context "when false" do
        let(:given) { false }

        it("is \"false\"") { is_expected.to eq("false") }
      end
    end

    context "with translate" do
      let(:name) { :translate }

      context "when true" do
        let(:given) { true }

        it("is yes") { is_expected.to eq("yes") }
      end

      context "when false" do
        let(:given) { false }

        it("is no") { is_expected.to eq("no") }
      end
    end

    %i[autocorrect autocomplete].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }

        context "when true" do
          let(:given) { true }

          it("is on") { is_expected.to eq("on") }
        end

        context "when false" do
          let(:given) { false }

          it("is off") { is_expected.to eq("off") }
        end
      end
    end

    context "with a keyword attribute's name in another case" do
      let(:name) { "ARIA-Pressed" }
      let(:given) { false }

      it("is the keyword") { is_expected.to eq("false") }
    end

    context "with nil for a keyword attribute" do
      let(:name) { :draggable }
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end

    context "with a data attribute" do
      let(:name) { :"data-open" }

      context "when true" do
        let(:given) { true }

        it("is boolean") { is_expected.to be_bare }
      end

      context "when false" do
        let(:given) { false }

        it("is left out") { is_expected.to be_omitted }
      end
    end
  end

  describe "#value for a URL" do
    subject(:value) { attribute.value }

    let(:name) { :href }

    context "with javascript:" do
      let(:given) { "javascript:alert(1)" }

      it("is left out") { is_expected.to be_omitted }
    end

    context "with javascript: in mixed case and whitespace" do
      let(:given) { " Java\tScr\nipt:alert(1)" }

      it("is left out") { is_expected.to be_omitted }
    end

    context "with javascript: after control characters" do
      let(:given) { "\x01 javascript:alert(1)" }

      it("is left out") { is_expected.to be_omitted }
    end

    context "with javascript: after other text" do
      let(:given) { "/javascript:alert(1)" }

      it("keeps it") { is_expected.to eq("/javascript:alert(1)") }
    end

    context "with javascript: spelled by character references" do
      let(:given) { "jav&#x09;ascript&colon;alert(1)" }

      it("keeps it, as text") { is_expected.to eq("jav&#x09;ascript&colon;alert(1)") }
    end

    context "with javascript: as a SafeString" do
      let(:given) { Kouyou::SafeString.new("javascript:void(0)") }

      it("keeps it") { is_expected.to eq("javascript:void(0)") }
    end

    context "with another URL" do
      let(:given) { "https://example.com/js" }

      it("keeps it") { is_expected.to eq("https://example.com/js") }
    end

    context "with javascript: anywhere in a values list" do
      let(:name) { :values }
      let(:given) { "#a;javascript:alert(1)" }

      it("is left out") { is_expected.to be_omitted }
    end

    context "with a values list without javascript:" do
      let(:name) { :values }
      let(:given) { "#a;#b" }

      it("keeps it") { is_expected.to eq("#a;#b") }
    end

    context "with javascript: in an attribute that isn't a URL" do
      let(:name) { :title }
      let(:given) { "javascript:" }

      it("keeps it") { is_expected.to eq("javascript:") }
    end
  end

  describe "#trusted?" do
    context "with a SafeString" do
      let(:given) { Kouyou::SafeString.new("Hi") }

      it { is_expected.to be_trusted }
    end

    context "with an html_safe? String" do
      let(:given) { Class.new(String) { def html_safe? = true }.new("Hi") }

      it { is_expected.to be_trusted }
    end

    context "with a String" do
      it { is_expected.not_to be_trusted }
    end
  end

  describe "#script?" do
    %w[onclick ONLOAD on_click srcdoc].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }
        let(:given) { nil }

        it { is_expected.to be_script }
      end
    end

    %w[on on-x title sandbox http-equiv].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }

        it { is_expected.not_to be_script }
      end
    end
  end

  describe "#url?" do
    %w[href src action formaction lowsrc dynsrc background ping data to from by values
       HREF xlink:href x:href].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }

        it { is_expected.to be_url }
      end
    end

    %w[title hreflang data-href].each do |attribute_name|
      context "with #{attribute_name}" do
        let(:name) { attribute_name }

        it { is_expected.not_to be_url }
      end
    end
  end

  describe "#javascript?" do
    context "with a trusted javascript: URL" do
      let(:name) { :href }
      let(:given) { Kouyou::SafeString.new(" JavaScript:void(0)") }

      it { is_expected.to be_javascript }
    end

    context "with another URL" do
      let(:name) { :href }
      let(:given) { "/javascript:x" }

      it { is_expected.not_to be_javascript }
    end

    context "with javascript: in an attribute that isn't a URL" do
      let(:given) { "javascript:x" }

      it { is_expected.not_to be_javascript }
    end
  end

  describe "#omitted?" do
    context "with a value" do
      it { is_expected.not_to be_omitted }
    end

    context "with nil" do
      let(:given) { nil }

      it { is_expected.to be_omitted }
    end

    context "with false for a boolean attribute" do
      let(:name) { :hidden }
      let(:given) { false }

      it { is_expected.to be_omitted }
    end
  end

  describe "#to_html" do
    subject(:html) { attribute.to_html }

    context "with text" do
      let(:given) { %(<"a"> & 'b') }

      it("writes it escaped, after a space") { is_expected.to eq(' title="&lt;&quot;a&quot;&gt; &amp; &#39;b&#39;"') }
    end

    context "with a character reference in the text" do
      let(:given) { "R&eacute;sum&eacute;" }

      it("keeps it as text") { is_expected.to eq(' title="R&amp;eacute;sum&amp;eacute;"') }
    end

    context "with true" do
      let(:name) { :required }
      let(:given) { true }

      it("writes a bare attribute") { is_expected.to eq(" required") }
    end

    context "with false for draggable" do
      let(:name) { :draggable }
      let(:given) { false }

      it("writes the keyword") { is_expected.to eq(' draggable="false"') }
    end

    context "when omitted" do
      let(:given) { nil }

      it("writes nothing") { is_expected.to eq("") }
    end

    context "with a trusted value" do
      let(:name) { :onclick }
      let(:given) { Kouyou::SafeString.new(%(go("&"))) }

      it("escapes it all the same") { is_expected.to eq(' onclick="go(&quot;&amp;&quot;)"') }
    end
  end

  describe "#==" do
    context "with a bare attribute and an empty one" do
      it { expect(described_class.new(:hidden, true)).to eq(described_class.new(:hidden, "")) }
    end

    it "is true for the same name and value" do
      expect(attribute).to eq(described_class.new("title", :Hi))
    end

    it "is false for another value" do
      expect(attribute).not_to eq(described_class.new(:title, "Bye"))
    end

    it "ignores trust" do
      expect(attribute).to eq(described_class.new(:title, Kouyou::SafeString.new("Hi")))
    end

    it "is false for another name" do
      expect(attribute).not_to eq(described_class.new(:alt, "Hi"))
    end

    it "finds an equal attribute as a Hash key" do
      expect({ attribute => 1 }[described_class.new("title", "Hi")]).to eq(1)
    end
  end

  describe "#inspect" do
    it "shows the attribute as written" do
      expect(attribute.inspect).to eq('#<Kouyou::Attribute title="Hi">')
    end
  end
end
