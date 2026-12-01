# frozen_string_literal: true

RSpec.describe Kouyou::SafeString do
  subject(:safe_string) { described_class.new(markup) }

  let(:markup) { +"<b>ok</b>" }

  it { is_expected.to be_frozen }

  it "keeps a copy of the markup" do
    expect { markup << "!" }.not_to change(safe_string, :to_s)
  end

  it "is html_safe?, as Rails expects" do
    expect(safe_string).to be_html_safe
  end

  it "converts implicitly to a String" do
    expect(String.new(safe_string)).to eq("<b>ok</b>")
  end
end
